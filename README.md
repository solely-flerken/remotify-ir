# Development

## Setup

After cloning, enable the repo's git hooks (they check commit messages against [Conventional Commits](https://www.conventionalcommits.org/)):

```sh
git config core.hooksPath .githooks
```

To test the app without any connected hardware run:

```sh
flutter run --dart-define=FAKE_HARDWARE=true
```

To import remote JSON files (export bundles or single remotes) into the app on a connected phone (PowerShell, needs `adb` and a debug build), run:

```powershell
./scripts/import-remotes.ps1 path\to\remote.json [more.json ...]
```

Remotes with the same id are replaced, and the app restarts to show them.

## Build

```sh
flutter build apk --release
```

Signed app bundle:

```sh
flutter build appbundle --release
```

Install on a connected device:

```sh
adb install -r .\build\app\outputs\flutter-apk\app-release.apk
```

## Release

Releases are fully automated via GitHub Actions. To deploy a new version:

1. **Update version** — Bump the version in `pubspec.yaml`
    - The **build number** must **always increase** and never reset across any version change
2. **Release notes** — Optionally update the `whatsnew/` directory
3. **Commit, tag & push** — Use the commit message format `🔖 vX.Y.Z+N`, create a matching tag (without the build number), and push:

```sh
git tag v1.0.0
git push origin v1.0.0
```
