# Reading — a Flutter REST client

A reading tracker for students: find a book in Open Library, put it on your shelf, and track how many pages you have read.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/prod.json
```
Demo sign-in: any email, password `reading2026`.

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

Full release build:
```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json -P force-version-code-ignoring-abi=true
```

## Architecture (five lines)
- `features/books/`, `features/shelf/`, `features/account/` — screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException
- repositories behind interfaces; fakes for tests and demo mode
- storage: shared_preferences (settings), secure storage (token), file cache
- `flutter test`: 22 tests — models, error mapping, one widget test per list

## Team
| Area | Owner | Reviewer |
|---|---|---|
| books, shelf, account, core, tests, release | Ramazan Tanirbergen | — (individual Lab 2) |

## Decisions
1. The catalogue is Open Library, because it needs no API key and its work page has nested objects (links). — Ramazan
2. The shelf lives on MockAPI, so the emulator and the phone see the same data with no setup. — Ramazan
3. Each API has its own ApiClient with its own host, and only the MockAPI client gets the SecureStore, so the token is never sent to Open Library. — Ramazan
4. `read<T>()` in `core/api/json.dart` checks every field, so a broken field is named in BadResponseException. — Ramazan
5. Numbers are read as `num` and converted, because MockAPI may send `120` or `120.0`. — Ramazan
6. The shelf list changes only after the server answers; add, save and remove use the item the server sent back. — Ramazan
7. Book details load in a FutureBuilder with the Future in a field, so leaving the screen mid-request leaves the console clean. — Ramazan
8. BooksModel ignores an older search that finishes after a newer one. — Ramazan
9. The search runs on Done, not on every key, so typing does not send a request per letter. — Ramazan
10. The status filter lives in shared_preferences: it is a setting, not a secret, and it should survive a restart. — Ramazan

## Pre-release checklist

- [x] applicationId is mine: kz.ramazan.reading_tracker (android/app/build.gradle.kts)
- [x] version bumped, versionCode from pubspec: 1.0.1+2 (pubspec.yaml)
- [x] release signed with my own upload key (docs/keytool.txt)
- [x] key and key.properties are gitignored and never in history (.gitignore, git log check)
- [ ] key backed up outside this laptop
- [x] INTERNET in the main manifest (AndroidManifest.xml)
- [x] only the permissions I use + iOS usage strings (CAMERA, Info.plist)
- [x] app name "Reading" (AndroidManifest.xml, Info.plist)
- [x] my own icon, adaptive on Android (flutter_launcher_icons)
- [x] my own splash, Android 12 included (flutter_native_splash)
- [x] built with env/prod.json, About shows prod (docs/about_release.png)
- [x] obfuscated, symbols archived per version (releases/1.0.0+1/, releases/1.0.1+2/, outside git)
- [ ] installed from the file on a real phone over mobile data (tested on the Android emulator so far)
- [x] flutter analyze 0, dart format clean, flutter test green, layer grep empty

## Quality

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 59 files (0 changed)

$ flutter test
00:06 +22: All tests passed!

$ sh tool/check_layers.sh
(nothing)
```
