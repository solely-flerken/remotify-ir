# Development

## Setup

After cloning, enable the repo's git hooks (they check commit messages against [Conventional Commits](https://www.conventionalcommits.org/)):

```sh
git config core.hooksPath .githooks
```

Reading a remote from a photo uses the user's own Anthropic API key, entered in Settings under AI features and stored only on the phone. No key is compiled into any build.

For debug builds you can skip typing it: create a git-ignored `secrets.json` in the project root:

```json
{"ANTHROPIC_API_KEY": "sk-ant-..."}
```

and pass it to `flutter run` with `--dart-define-from-file=secrets.json`. On launch, a debug build stores that key when none is stored yet. Release builds ignore it.

To test the app without any connected hardware run:

```sh
flutter run --dart-define=FAKE_HARDWARE=true
```

## IR database

New remotes can be chosen from `assets/ir_index.json`, a compact index of [Flipper-IRDB](https://github.com/Lucaslhm/Flipper-IRDB) (CC0). To rebuild it from the pinned commit (needs `git`):

```sh
dart run tool/update_ir_index.dart
```

The same commit always gives the same file. To move to a newer database, pass `--latest` and set `pinnedIrdbCommit` in `tool/irdb_config.dart` to the commit it prints. If the build reports an unknown device type, add it to `deviceTypes` in `lib/features/remotes/domain/device_type.dart` and to `deviceTypeName` in both `lib/l10n/app_*.arb` files, run `flutter gen-l10n`, and run the update again.

## Debug

Debug builds use the application ID `com.solely.remotify_ir.debug`, so they install next to the release build. To read the app's shared preferences from a debug build:

```sh
adb shell "run-as com.solely.remotify_ir.debug cat shared_prefs/FlutterSharedPreferences.xml"
```

To import remote JSON files (export bundles or single remotes) into the app on a connected phone (PowerShell, needs `adb` and a debug build), run:

```powershell
./scripts/import-remotes.ps1 path\to\remote.json [more.json ...]
```

Remotes with the same id are replaced, and the app restarts to show them.

## Build

```sh
flutter build apk --release --dart-define-from-file=secrets.json
```

Signed app bundle:

```sh
flutter build appbundle --release --dart-define-from-file=secrets.json
```

Release builds are signed with the upload key from `android/key.properties` and `android/app/remotify_ir_upload_keystore.jks`.

Install on a connected device:

```sh
adb install -r .\build\app\outputs\flutter-apk\app-release.apk
```

## Release

Releases are fully automated via GitHub Actions. To deploy a new version:

1. **Update version** — Bump the version in `pubspec.yaml`
    - The **build number** must **always increase** and never reset across any version change
2. **Release notes** — Optionally update the `whatsnew/` directory
3. **Commit, tag & push** — Use the commit message format `chore(release): vX.Y.Z+N`, create a matching tag (without the build number), and push:

```sh
git tag v1.0.0
git push origin v1.0.0
```

The tag starts `.github/workflows/release.yml`, which builds the signed APK and app bundle, creates a GitHub release and uploads the bundle to the Play Store internal track.

### Required GitHub secrets

| Secret                 | Value                                             |
|------------------------|---------------------------------------------------|
| `KEYSTORE_BASE64`      | `remotify_ir_upload_keystore.jks`, base64-encoded |
| `KEYSTORE_PASSWORD`    | `storePassword` from `key.properties`             |
| `KEY_ALIAS`            | `keyAlias` from `key.properties`                  |
| `KEY_PASSWORD`         | `keyPassword` from `key.properties`               |
| `SERVICE_ACCOUNT_JSON` | Google Play service account key (JSON)            |
