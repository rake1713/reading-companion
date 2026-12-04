# Reading companion — a Flutter REST client

A KBTU student finds a book in Open Library, puts it on a personal shelf, and sees how far they got in every book.

| ![books](docs/screen_books.png) | ![book](docs/screen_book.png) | ![shelf entry](docs/screen_shelf_entry.png) | ![offline](docs/screen_offline.png) | ![shelf](docs/screen_shelf.png) |
|---|---|---|---|---|

Demo of the main flow (2 min): [docs/demo.mp4](docs/demo.mp4)

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/prod.json
```
Sign-in: any email, password `reading2026`.

Release APK (arm64): see **Releases** → v1.2.0 — install on any Android phone.

Build the release:
```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json -P force-version-code-ignoring-abi=true
```

## Architecture (five lines)
- `features/books/`, `features/shelf/`, `features/account/` — screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException, 401 signs out
- repositories behind interfaces; fakes for tests and demo mode
- storage: shared_preferences (settings), secure storage (token), file cache (last search)
- `flutter test`: 78 tests — models, error mapping, paging, the join, the auth gate, one widget test per feature

## Team
| Area | Owner | Reviewer |
|---|---|---|
| books, shelf, account, core, tests, release | Ramazan Tanirbergen | — (individual project) |

## Decisions
Nineteen one-line decisions with the rejected alternative: [docs/decisions.md](docs/decisions.md). The scope is in [PROPOSAL.md](PROPOSAL.md).

## Pre-release checklist

- [x] applicationId is mine: kz.ramazan.reading_companion (android/app/build.gradle.kts)
- [x] version bumped to 1.2.0+3, versionCode from pubspec (pubspec.yaml)
- [x] release signed with my own upload key (docs/keytool.txt)
- [x] key and key.properties are gitignored and never in history (.gitignore, git log check)
- [ ] key backed up outside this laptop
- [x] INTERNET in the main manifest (AndroidManifest.xml)
- [x] only the permissions I use + iOS usage strings (CAMERA, Info.plist)
- [x] app name "Reading" (AndroidManifest.xml, Info.plist)
- [x] my own icon, adaptive on Android (flutter_launcher_icons)
- [x] my own splash, Android 12 included (flutter_native_splash)
- [x] built with env/prod.json, About shows prod (docs/screenshot_about_release.png)
- [x] obfuscated, symbols archived per version (releases/1.0.0+1, 1.1.0+2 and 1.2.0+3, outside git)
- [ ] installed from the file on a real phone over mobile data (tested on the Android emulator so far)
- [x] flutter analyze 0, dart format clean, flutter test green, layer grep empty

## Quality

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 86 files (0 changed)

$ flutter test
+78: All tests passed!

$ sh tool/check_layers.sh
(nothing)
```
