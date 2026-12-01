# Packages

Checked on pub.dev on 2026-12-01. One line each: what it is for and why I keep it.

| package | version | publisher | released | platforms | points | dependencies | verdict |
|---|---|---|---|---|---|---|---|
| http | 1.6.0 | dart.dev | 2025-11-10 | all 6 | 160/160 | 4 (async, http_parser, meta, web) | Keep: the Dart team's client, small, and MockClient makes the error tests possible. |
| provider | 6.1.5+1 | dash-overflow.net | 2025-08-19 | all 6 | 150/160 | 3 (flutter, nested, collection) | Keep: the course's state tool, tiny, watch / read / select is all I use. |
| shared_preferences | 2.5.6 | flutter.dev | 2026-10-05 | all 6 | 160/160 | only its own platform packages | Keep: Flutter team, for dark mode, the shelf filter and the photo path, nothing secret. |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | 2026-09-16 | all 6 | 160/160 | only its own platform packages | Keep: Keychain / Keystore for the token, verified publisher, updated this year. |
| path_provider | 2.1.6 | flutter.dev | 2026-06-15 | 5, no web | 160/160 | only its own platform packages | Keep: gives the Documents folder for the book cache and the photo. |
| image_picker | 1.2.4 | flutter.dev | 2026-10-06 | all 6 | 160/160 | only its own platform packages | Keep: Flutter team, camera and gallery for the profile photo. |
| permission_handler | 13.0.2 | baseflow.com | 2026-09-04 | android, ios, windows, web | 160/160 | only its own platform packages | Keep: the only way to see permanentlyDenied and open the app settings. |
| url_launcher | 6.3.3 | flutter.dev | 2026-10-02 | all 6 | 160/160 | only its own platform packages | Keep: opens the book links in the browser, returns a bool I check. |
| package_info_plus | 10.2.2 | fluttercommunity.dev | 2026-10-01 | all 6 | 150/160 | 10 (ffi, http, win32, ...) | Keep: version and build number for About; the most dependencies here, but Flutter Community keeps it up. |
| flutter_launcher_icons (dev) | 0.14.4 | fluttercommunity.dev | 2025-06-10 | 5, no web | 150/160 | 7 (image, yaml, args, ...) | Keep: dev only, runs once to make the icons, not in the APK. |
| flutter_native_splash (dev) | 2.4.8 | jonhanson.net | 2026-05-29 | android, ios, web | 150/160 | 11 (image, xml, html, ...) | Keep: dev only, makes the splash including Android 12. |
| flutter_lints (dev) | 6.0.0 | flutter.dev | 2025-05-27 | all 6 | 160/160 | 1 (lints) | Keep: the lint set for flutter analyze. |
