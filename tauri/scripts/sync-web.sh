#!/usr/bin/env bash
# Refreshes tauri/src from the web app in the parent folder and syncs VERSION
# into package.json, package-lock.json and the Tauri config/manifest files.
set -euo pipefail

TAURI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$(cd "$TAURI_DIR/.." && pwd)"
VERSION="$(tr -d '\r\n[:space:]' < "$APP_DIR/VERSION")"

if [[ -z "$VERSION" ]]; then
  echo "VERSION is empty: $APP_DIR/VERSION" >&2
  exit 1
fi

rm -rf "$TAURI_DIR/src"
mkdir -p "$TAURI_DIR/src"

for f in index.html magic8ball.html help.html DEMO.html favicon.png favicon.ico manifest.json magic8ball.png shake.wav; do
  cp "$APP_DIR/$f" "$TAURI_DIR/src/$f"
done
cp "$APP_DIR/VERSION" "$TAURI_DIR/src/VERSION"

cp -R "$APP_DIR/icons" "$TAURI_DIR/src/icons"

node - "$TAURI_DIR" "$VERSION" <<'NODE'
const fs = require('fs');
const path = require('path');
const [dir, version] = process.argv.slice(2);

function updateJson(file, mutate) {
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  mutate(data);
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + '\n');
}

updateJson(path.join(dir, 'package.json'), (pkg) => {
  pkg.version = version;
});

const lockPath = path.join(dir, 'package-lock.json');
if (fs.existsSync(lockPath)) {
  updateJson(lockPath, (lock) => {
    lock.version = version;
    if (lock.packages && lock.packages['']) lock.packages[''].version = version;
  });
}

updateJson(path.join(dir, 'src-tauri', 'tauri.conf.json'), (conf) => {
  conf.version = version;
});

const cargoPath = path.join(dir, 'src-tauri', 'Cargo.toml');
let cargo = fs.readFileSync(cargoPath, 'utf8');
cargo = cargo.replace(/^version = "[^"]*"/m, `version = "${version}"`);
fs.writeFileSync(cargoPath, cargo);

const cargoLockPath = path.join(dir, 'src-tauri', 'Cargo.lock');
if (fs.existsSync(cargoLockPath)) {
  let cargoLock = fs.readFileSync(cargoLockPath, 'utf8');
  cargoLock = cargoLock.replace(/(name = "magic8ball"\nversion = ")[^"]*"/, `$1${version}"`);
  fs.writeFileSync(cargoLockPath, cargoLock);
}
NODE

echo "Synced tauri/src and Tauri version fields to $VERSION"
