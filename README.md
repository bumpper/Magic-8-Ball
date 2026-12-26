# Magic 8 Ball

A free, self-contained web version of the classic Magic 8 Ball toy. Ask a yes-or-no
question, then tap the ball — or give your phone a firm shake — and one of the 20
traditional answers floats up in the window.

![Magic 8 Ball](magic8ball.png)

**Live version:** <https://radius.center/magic8ball/>

Current version: **1.5.0** — see [Version history](#version-history) and the
[version badge on the help page](https://radius.center/magic8ball/help.html).

## Features

- **The classic 20 answers** — 10 positive, 5 non-committal and 5 negative replies,
  chosen at random (50% yes, 25% maybe, 25% no).
- **Tap or shake** — tap anywhere on the ball, or shake your phone. On iOS the browser
  asks for motion-sensor permission on your first tap; the shake feature requires HTTPS.
- **Dark and light mode** — toggle in the top corner; your choice is remembered.
- **Made for phones** — enlarged controls and text on small screens.
- **Sound and animation** — the ball shakes and answers float up, with a shake sound.
- **Help page** — `help.html` explains how to use the app, the toy's history, all 20
  answers, question tips and fun ways to play.
- **Android app** — `magic8ball.apk` packages the live site as a Trusted Web Activity
  (see [Android app](#android-app)).
- **Desktop apps** — native offline builds with Tauri 2 for Windows, Linux and macOS,
  x64 and ARM64 (see [Desktop app](#desktop-app)).
- **Self-host installer** — `INSTALL.sh` (macOS/Linux) and `INSTALL.ps1` (Windows) fetch
  the latest version from GitHub into a local web server.
- **Version tracking** — `VERSION` is the source of truth for the app, the help page,
  this README, the Android package and the desktop builds.

## How to use it

1. **Ask a yes-or-no question.** Think it clearly or say it aloud, for example:
   "Should I call them today?"
2. **Tap the ball.** On a phone you can also give the device a firm shake.
3. **Read your answer.** The reply floats up in the window.
4. **Ask again whenever you like.** Every tap picks a fresh, random answer.

## The 20 answers

| Positive (10) | Non-committal (5) | Negative (5) |
| --- | --- | --- |
| It is certain | Reply hazy, try again | Don't count on it |
| It is decidedly so | Ask again later | My reply is no |
| Without a doubt | Better not tell you now | My sources say no |
| Yes definitely | Cannot predict now | Outlook not so good |
| You may rely on it | Concentrate and ask again | Very doubtful |
| As I see it, yes | | |
| Most likely | | |
| Outlook good | | |
| Yes | | |
| Signs point to yes | | |

## A little history

The Magic 8 Ball was invented in 1946 by Albert C. Carter, whose mother worked as a
clairvoyant and used a spirit-writing device. Carter built a liquid-filled cylinder he
called the Syco-Seer, in which an answer would float into view when it was turned over.

With investors Max Levinson and Abe Bookman — who together formed Alabe Crafts — the
device was briefly sold as an iridescent crystal ball. Then in 1950, Chicago's Brunswick
Billiards asked Alabe to make a version shaped like the familiar black-and-white 8 ball.
The icon was born.

Inside the real toy sits a white 20-sided die (an icosahedron) floating in dark-blue dyed
alcohol. Each face carries one of the answers in raised letters; turning the ball
window-up presses a face against the window, and the raised letters displace the dye so
the reply reads as white wording on blue. Dr. Lucien Cohen, a psychology professor at the
University of Cincinnati, wrote the original 20 responses.

Alabe sold the toy to Ideal Toys in 1971; Tyco took over in 1987 and Mattel in 1997. About
a million were sold a year as of 2015, and the ball earned a spot in the National Toy Hall
of Fame in 2018. It even had a famous cameo in *Toy Story* (1995), where it told Woody
"Don't count on it."

Read more in the app's [help page](help.html) or on
[Wikipedia](https://en.wikipedia.org/wiki/Magic_8_Ball).

## Install it on your own web server

Magic 8 Ball is static HTML and JavaScript: it needs **no Node.js, PHP, or database** —
only **Git** (to fetch the app from GitHub) and a **web server** (Apache, Nginx, or IIS on
Windows).

Two installers are included because Windows and Unix systems do not share a built-in
scripting runtime — there is no single script that runs out of the box on all three:

| OS | Script | Run it with |
| --- | --- | --- |
| Windows | `INSTALL.ps1` | PowerShell (as Administrator, so IIS and `C:\inetpub` can be written): `powershell -ExecutionPolicy Bypass -File .\INSTALL.ps1` |
| macOS | `INSTALL.sh` | Terminal: `./INSTALL.sh` (or `bash INSTALL.sh`) |
| Linux | `INSTALL.sh` | Terminal: `./INSTALL.sh` (or `sudo bash INSTALL.sh`) |

Each script:

1. Detects the operating system and package manager (apt, dnf, yum, pacman, zypper, Homebrew, winget/Chocolatey, IIS on Windows).
2. Checks the pre-requirements — Git and a web server (Apache or Nginx on macOS/Linux, IIS on Windows).
3. If something is missing, explains that it is needed and asks before installing the latest stable version. If it is already installed, checks whether a newer stable version is available and asks whether you would like to upgrade — the upgrade is optional.
4. Clones the latest version of the app from `https://github.com/bumpper/Magic-8-Ball.git` and copies it into the web server's document root in a folder named `magic8ball`, e.g. `/var/www/html/magic8ball`, `/Library/WebServer/Documents/magic8ball`, or `C:\inetpub\wwwroot\magic8ball`.
5. Prints the installed version, folder, URL (`http://localhost/magic8ball/`), help page and Android APK link when finished.

Options: `--yes` / `-Yes` accept the prompts non-interactively, `--dry-run` / `-DryRun`
show what would happen without changing anything, and `--webroot DIR` / `-WebRoot DIR`
override the detected document root. `INSTALL.sh` also accepts `--server apache|nginx`.

## Android app

`magic8ball.apk` is the Magic 8 Ball web app wrapped as an Android Trusted Web Activity,
pointing at `https://radius.center/magic8ball/`. It opens full-screen without browser
controls and always shows the live site, so web updates appear in the installed app
automatically. The APK's `versionName` mirrors the web app's version (`VERSION`) and its
`versionCode` is `major*10000 + minor*100 + patch`.

- Download or sideload: `https://radius.center/magic8ball/magic8ball.apk` — copy it to the
  phone and tap it, or `adb install magic8ball.apk`.
- Package: `center.radius.magic8ball`; the signing certificate SHA-256 is verified through
  `https://radius.center/.well-known/assetlinks.json`.
- Rebuilt on every release: bump `VERSION`, update the version badge and README, then run
  the Android build (`magic8ball-android/build-apk.sh` in this folder), which
  regenerates the APK as `magic8ball.apk` and copies it into this folder.
- iOS: `magic8ball.ipa` is only packaged on a macOS machine with Xcode (via
  `magic8ball-ios/build-ipa.sh` in this folder); it is skipped on Windows until the update
  is run from a Mac.
- The `magic8ball-android/` and `magic8ball-ios/` build projects live inside this folder
  for local use and are listed in `.gitignore`, so they are not committed or deployed
  (the Android folder holds the private signing key).

## Desktop app

Native offline builds of Magic 8 Ball using **Tauri 2** (2.13.1). The web app is copied
into `tauri/src/` and embedded in the executable, so the desktop builds need no browser
and no internet connection. The Tauri project lives in `tauri/`; see
[`tauri/README.md`](tauri/README.md) for the build recipe (Windows, Linux via the VPS
Docker container, macOS on a Mac, each for x64 and ARM64).

| OS | Architecture | Files in this folder |
| --- | --- | --- |
| Windows | x64 | `magic8ball.exe` — standalone executable, no installer |
| Windows | ARM64 | `magic8ball-arm64.exe` — standalone executable, no installer |
| Linux | x64 | `magic8ball` (binary), `magic8ball.deb`, `magic8ball.rpm` |
| Linux | ARM64 | `magic8ball-arm64` (binary), `magic8ball-arm64.deb`, `magic8ball-arm64.rpm` |
| macOS | Apple Silicon | `magic8ball-arm64.dmg` (built on a Mac) |
| macOS | Intel | `magic8ball.dmg` (built on a Mac) |

- ARM64 deliverables always carry the `-arm64` suffix.
- The version displayed in the app (on the help page) and stored in the packages is
  synced from `VERSION` by `tauri/scripts/sync-web.sh`.
- The desktop builds are refreshed on every app update, together with the APK and IPA,
  so they stay in step with `VERSION`.
- The macOS builds are produced on macOS only (Tauri needs the Xcode SDK); until they
  are built on a Mac there are no `.dmg` files in the folder, and on macOS the web app
  can still be used from Safari.

## Version history

Versioning is semantic (`MAJOR.MINOR.PATCH`): new features bump the minor version, fixes
and housekeeping bump the patch version. `VERSION` is the source of truth. On every
update, the same number must be updated in all of these places:

1. `VERSION`
2. The **Current version** line at the top of this README (`Current version: **X.Y.Z**`) and a new row in the [Version history](#version-history) table
3. The version badge at the top of `help.html` and the `app-version` meta tags in `magic8ball.html` and `help.html`
4. The Android `versionName` (via `magic8ball-android/build-apk.sh`, which reads `VERSION`)
5. The Tauri desktop project — `tauri/scripts/sync-web.sh` copies the web app into
   `tauri/src/` and writes `VERSION` into `package.json`, `package-lock.json`,
   `src-tauri/tauri.conf.json`, `src-tauri/Cargo.toml` and `src-tauri/Cargo.lock`;
   then rebuild the desktop packages (`magic8ball.exe`, `magic8ball-arm64.exe`, the
   Linux binaries/deb/rpm and, on a Mac, the `.dmg` files)

The app was unversioned until 1.5.0. Earlier versions below are reconstructed from the
repository history:

| Version | Date | Changes |
| --- | --- | --- |
| 1.0.0 | 2025-10-02 | Initial release: the 20 classic answers, tap to shake, light/dark mode, shake sound and float-up reveal animation |
| 1.1.0 | 2025-10-04 | Answers "come into focus": blur and float-up transition when a reply appears |
| 1.1.1 | 2025-10-05 | Ball drop shadow for appearance |
| 1.2.0 | 2025-10-10 | Optional Tauri desktop wrapper configs (`tauri/`) |
| 1.2.1 | 2025-10-14 | Updated icon set (`favicon.png` and Tauri icons) |
| 1.2.2 | 2025-11-09 | Tauri package update |
| 1.2.3 | 2026-07-14 | Visual Studio solution files added |
| 1.3.0 | 2026-11-26 | Restyled dark/light toggle switch with sun and moon icons and keyboard support; restyled help button |
| 1.4.0 | 2026-12-06 | Mobile display: enlarged controls, ball sized to the screen, smaller answer circle; shake-to-answer with first-tap motion permission on iOS; new help page; `index.html` redirect with mobile viewport; refreshed ball artwork |
| 1.4.1 | 2026-12-07 | README, SEO metadata and structured data |
| 1.5.0 | 2026-12-23 | Version tracking (`VERSION`); version badge at the top of the help page; installers (`INSTALL.sh`, `INSTALL.ps1`); web manifest and icons; Android APK (`magic8ball.apk`) and iOS project (`magic8ball-ios`); Tauri desktop apps updated to Tauri 2.13.1 with the current web app embedded: standalone Windows exe (x64 + ARM64), Linux binary/deb/rpm (x64 + ARM64), macOS build instructions |

## Files

| File | Purpose |
| --- | --- |
| `magic8ball.html` | The app (self-contained HTML/CSS/JS) |
| `index.html` | Landing page that redirects to `magic8ball.html` with a mobile viewport |
| `help.html` | Help, history, answers, tips and FAQ, with the version badge at the top |
| `VERSION` | Current app version (semantic `MAJOR.MINOR.PATCH`), read by the release process, the Android build and the Tauri sync script |
| `manifest.json`, `icons/` | Web app manifest and Android/PWA icons (192, 512, maskable 512) |
| `magic8ball.apk` | Android Trusted Web Activity package of the live app |
| `magic8ball.exe`, `magic8ball-arm64.exe` | Windows desktop builds (x64, ARM64) — standalone executables |
| `magic8ball`, `magic8ball.deb`, `magic8ball.rpm` | Linux x64 desktop build: binary, Debian/Ubuntu and Fedora/RHEL packages |
| `magic8ball-arm64`, `magic8ball-arm64.deb`, `magic8ball-arm64.rpm` | Linux ARM64 desktop build |
| `INSTALL.sh` | Installer for macOS and Linux |
| `INSTALL.ps1` | Installer for Windows |
| `magic8ball.png` | The ball artwork |
| `shake.wav` | Shake sound |
| `favicon.png`, `favicon.ico` | Site icons |
| `DEMO.html` | Demo page |
| `tauri/` | Tauri 2 desktop project (see [`tauri/README.md`](tauri/README.md)) |

## Running locally

Because the shake-to-answer feature uses the DeviceMotion API, it only works over HTTPS
(or on `localhost`). For quick local previews, serve the folder instead of opening the
file directly:

```sh
npx serve .
# or
python -m http.server
```

Tapping the ball works everywhere, even over `file://` (except on iOS Safari, where
motion permission needs HTTPS).

## License

[MIT](LICENSE)

## Disclaimer

This is a free fan tribute using the classic 20 responses. It is not affiliated with or
endorsed by Mattel, the current maker of the toy. For entertainment only — not medical,
legal, financial or safety advice.
