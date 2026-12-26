#!/usr/bin/env bash
# Syncs the web app into tauri/src, builds Linux x64 and ARM64 binaries,
# debs and rpms in the VPS Docker container, and copies them next to index.html.
# With --gather-only, skip sync/upload/build launch, wait for the existing
# remote builds and copy the artifacts (after an interrupted wait).
set -euo pipefail

GATHER_ONLY=0
if [[ "${1:-}" == "--gather-only" ]]; then GATHER_ONLY=1; fi

TAURI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$(cd "$TAURI_DIR/.." && pwd)"
VERSION="$(tr -d '\r\n[:space:]' < "$APP_DIR/VERSION")"
CONTAINER="dominos-tauri-build"
HOST_WORK="/root/dominos-tauri-build/work/magic8ball"   # on the VPS, mounted as /work in the container
WORK="/work/magic8ball"                                  # same folder inside the container
# Reuse scalpel's cargo target dir when present: dependencies are identical, so
# only the magic8ball crate compiles (~minutes instead of a fresh Tauri build).
HOST_CACHE="/root/dominos-tauri-build/work/scalpel/tauri/src-tauri/target"

wait_for_build() {
  local arch="$1"
  echo "Waiting for Linux $arch build..."
  while ! ssh radius "test -f $HOST_WORK/$arch-build.exit" 2>/dev/null; do sleep 10; done
  local rc
  rc="$(ssh radius "cat $HOST_WORK/$arch-build.exit" | tr -d '\r\n')"
  if [[ "$rc" != "0" ]]; then
    echo "Linux $arch build failed (exit $rc):" >&2
    ssh radius "tail -40 $HOST_WORK/$arch-build.log $HOST_WORK/npm.log 2>/dev/null" >&2
    exit 1
  fi
}

if [[ "$GATHER_ONLY" == 0 ]]; then
  "$TAURI_DIR/scripts/sync-web.sh"

  tar -czf - -C "$APP_DIR" --exclude='tauri/node_modules' --exclude='tauri/src-tauri/target' --exclude='tauri/src-tauri/gen' tauri \
    | ssh radius "rm -rf $HOST_WORK && mkdir -p $HOST_WORK && tar -xzf - -C $HOST_WORK"

  ssh radius "cat > $HOST_WORK/build-x64.sh <<'EOF'
#!/bin/bash
export PATH=/root/.cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
rm -f $WORK/x64-build.exit
cd $WORK/tauri
npm install --no-audit --no-fund > $WORK/npm.log 2>&1 || { echo 1 > $WORK/x64-build.exit; exit 1; }
if [ -d $WORK/../scalpel/tauri/src-tauri/target ]; then export CARGO_TARGET_DIR=$WORK/../scalpel/tauri/src-tauri/target; fi
CARGO_BUILD_JOBS=2 npx tauri build --bundles deb,rpm > $WORK/x64-build.log 2>&1
rc=\$?
echo \$rc > $WORK/x64-build.exit
exit \$rc
EOF
cat > $HOST_WORK/build-arm64.sh <<'EOF'
#!/bin/bash
export PATH=/root/.cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
rm -f $WORK/arm64-build.exit
cd $WORK/tauri
export CC_aarch64_unknown_linux_gnu=/usr/local/bin/aarch64-sysroot-gcc
export CXX_aarch64_unknown_linux_gnu=/usr/local/bin/aarch64-sysroot-g++
export AR_aarch64_unknown_linux_gnu=/usr/bin/aarch64-linux-gnu-ar
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=/usr/local/bin/aarch64-sysroot-gcc
export PKG_CONFIG_ALLOW_CROSS=1
export PKG_CONFIG_SYSROOT_DIR=/opt/arm64-sysroot
export PKG_CONFIG_LIBDIR=/opt/arm64-sysroot/usr/lib/aarch64-linux-gnu/pkgconfig:/opt/arm64-sysroot/usr/share/pkgconfig:/usr/share/pkgconfig
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_RUSTFLAGS='-C link-arg=-Wl,-rpath-link,/opt/arm64-sysroot/usr/lib/aarch64-linux-gnu -C link-arg=-Wl,-rpath-link,/opt/arm64-sysroot/lib/aarch64-linux-gnu'
if [ -d $WORK/../scalpel/tauri/src-tauri/target ]; then export CARGO_TARGET_DIR=$WORK/../scalpel/tauri/src-tauri/target; fi
# One job at a time: the container is capped at 1.66 GB RAM and two parallel
# aarch64 gtk/webkit compiles get OOM-killed when other apps build alongside.
export CARGO_BUILD_JOBS=1
# The aarch64 gtk compile needs ~1 GB and gets SIGKILLed when neighbors are busy.
# Retry (cargo resumes from its cache) until it catches a quiet window; every
# attempt re-joins the shared cargo lock queue.
rc=1
for attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
  echo \"attempt \$attempt \$(date -u)\" >> $WORK/arm64-attempts.log
  npx tauri build --target aarch64-unknown-linux-gnu --bundles deb,rpm > $WORK/arm64-build.log 2>&1
  rc=\$?
  if [ \$rc -eq 0 ]; then break; fi
  sleep 30
done
echo \$rc > $WORK/arm64-build.exit
exit \$rc
EOF
chmod +x $HOST_WORK/build-x64.sh $HOST_WORK/build-arm64.sh"

  echo "Building Linux x64 in container..."
  ssh radius "docker exec -d $CONTAINER bash $WORK/build-x64.sh"
  wait_for_build x64
  echo "Building Linux ARM64 in container..."
  ssh radius "docker exec -d $CONTAINER bash $WORK/build-arm64.sh"
fi

wait_for_build x64
wait_for_build arm64

TARGET="$HOST_WORK/tauri/src-tauri/target"
if ssh radius "test -d $HOST_CACHE"; then TARGET="$HOST_CACHE"; fi
TAR="$HOST_WORK/magic8ball-linux-$VERSION.tar.gz"
# The shared target dir also holds other apps' packages, so pick only the
# Magic 8 Ball bundles (newest match) in each bundle folder.
ssh radius "cd $TARGET && { \
  ls -1 release/magic8ball; \
  ls -1t \"release/bundle/deb/Magic 8 Ball\"_*_amd64.deb | head -1; \
  ls -1t \"release/bundle/rpm/Magic 8 Ball\"-*.x86_64.rpm | head -1; \
  ls -1 aarch64-unknown-linux-gnu/release/magic8ball; \
  ls -1t \"aarch64-unknown-linux-gnu/release/bundle/deb/Magic 8 Ball\"_*_arm64.deb | head -1; \
  ls -1t \"aarch64-unknown-linux-gnu/release/bundle/rpm/Magic 8 Ball\"-*.aarch64.rpm | head -1; \
} > $HOST_WORK/artifacts.txt && tar -czf $TAR -T $HOST_WORK/artifacts.txt"
scp -q "radius:$TAR" "$APP_DIR/.magic8ball-linux-$VERSION.tar.gz"

STAGE="$(mktemp -d)"
tar -xzf "$APP_DIR/.magic8ball-linux-$VERSION.tar.gz" -C "$STAGE"
rm -f "$APP_DIR/.magic8ball-linux-$VERSION.tar.gz"

# Git Bash turns .../magic8ball into .../magic8ball.exe when the Windows exe
# exists (cp and cygpath both do), so convert only the destination folder and
# join the plain file name inside PowerShell.
copy_to_app() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      local src dst_dir dst_name
      src="$(cygpath -w "$1")"
      dst_dir="$(cygpath -w "$(dirname "$2")")"
      dst_name="$(basename "$2")"
      powershell.exe -NoProfile -Command "Copy-Item -LiteralPath '$src' -Destination (Join-Path '$dst_dir' '$dst_name') -Force" ;;
    *) cp "$1" "$2" ;;
  esac
}

copy_to_app "$STAGE/release/magic8ball" "$APP_DIR/magic8ball"
copy_to_app "$STAGE"/release/bundle/deb/"Magic 8 Ball"_*_amd64.deb "$APP_DIR/magic8ball.deb"
copy_to_app "$STAGE"/release/bundle/rpm/"Magic 8 Ball"-*.x86_64.rpm "$APP_DIR/magic8ball.rpm"
copy_to_app "$STAGE/aarch64-unknown-linux-gnu/release/magic8ball" "$APP_DIR/magic8ball-arm64"
copy_to_app "$STAGE"/aarch64-unknown-linux-gnu/release/bundle/deb/"Magic 8 Ball"_*_arm64.deb "$APP_DIR/magic8ball-arm64.deb"
copy_to_app "$STAGE"/aarch64-unknown-linux-gnu/release/bundle/rpm/"Magic 8 Ball"-*.aarch64.rpm "$APP_DIR/magic8ball-arm64.rpm"
rm -rf "$STAGE"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) ;;
  *) chmod +x "$APP_DIR/magic8ball" "$APP_DIR/magic8ball-arm64" ;;
esac
echo "Linux builds $VERSION placed in $APP_DIR: magic8ball, magic8ball.deb, magic8ball.rpm, magic8ball-arm64, magic8ball-arm64.deb, magic8ball-arm64.rpm"
