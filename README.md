# stanTime

Flutter application, currently branded as **stanTime**.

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

> If the workflow cannot push to `main`, check **Settings → Actions → General →
> Workflow permissions** and enable **Read and write permissions**.
