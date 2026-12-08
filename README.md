# stanTime

Flutter application, currently branded as **stanTime**.

## Features

- Month calendar with neutral weekdays, yellow Saturdays and red Sundays.
- Day editor: work start/end, computed daily work time, driving time,
  multiple 45-minute breaks, daily breaks, optional break with a note,
  leave checkbox and a weekend break with custom start/end date and time.
- Week summary: total work, driving and breaks, plus weekend breaks summed in
  the week in which they started.
- Leave mode on the calendar: select a date range to mark whole period as
  leave; individual days can be unchecked later, which splits the range.
- Local persistence on the device, JSON export/share/e-mail and import from a
  file or pasted text.
- Custom truck-and-clock launcher icon for Android, iOS, web, Windows and macOS
  (source: `assets/icon/app_icon.png`, generated with `flutter_launcher_icons`).

## Run locally

```bash
flutter pub get
flutter run
```

## Update the app version

Change only the `version` field in `pubspec.yaml`, for example:

```yaml
version: 1.1.0+2
```

The version and build number are injected into the app at build time via
`--dart-define`, so no Dart file needs to be edited.

## Build for GitHub Pages locally

```powershell
.\scripts\build_web.ps1
```

The build uses `--base-href /stanTime/` to match the repository path on
GitHub Pages. Output goes to `docs/`, which is the folder served by GitHub Pages.

## Deploy to GitHub Pages (branch method)

One-time setup in the repository settings:

1. **Settings → Pages → Build and deployment → Source:** select **Deploy from a branch**.
2. **Branch:** `main`, **folder:** `/docs` → Save.
3. Connect this folder to the repository:

```bash
git init
git remote add origin https://github.com/smietanas/stanTime.git
git add .
git commit -m "Initial stanTime project with GitHub Pages deployment"
git branch -M main
git push -u origin main
```

The app is then available at https://smietanas.github.io/stanTime/

## Releasing an update

Bump `version` in `pubspec.yaml`, commit, and push to `main`. The
`.github/workflows/deploy.yml` workflow runs `flutter analyze` and `flutter test`,
rebuilds `docs/`, and commits the generated files back to `main`. GitHub Pages
publishes them automatically from the branch.

You can also run `.\scripts\build_web.ps1` locally, commit `docs/`, and push
manually. The workflow skips runs triggered by its own `[skip ci]` commits.

## Building the Android APK and publishing an update

Run both scripts from the project root:

```powershell
.\scripts\build_web.ps1
.\scripts\build_apk.ps1
```

`build_apk.ps1` builds a release APK with the version from `pubspec.yaml`,
copies it to `docs/stanTime-<version>.apk` (for example
`docs/stanTime-1.0.0.apk`), and generates `docs/update.json` from the
root `update.json` template (edit `notes` there before releasing). Commit and
push `docs/` so GitHub Pages serves both files.

In the app, tap the update icon (AppBar or bottom-right) to compare the
installed version with `update.json`. When a newer version is published, the
app offers to open the APK download link. Install the downloaded APK on the
phone to complete the update.

> If the workflow cannot push to `main`, check **Settings → Actions → General →
> Workflow permissions** and enable **Read and write permissions**.
