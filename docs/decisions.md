# Decisions

One line each: what I chose, what I did not choose, and why. Owner: Ramazan Tanirbergen (individual project).

1. Open Library for the catalogue, not REST Countries — REST Countries now needs an API key; Open Library has none and has paging and nested links. — Ramazan
2. MockAPI for the shelf, not a local Mockoon — the same https URL works from the emulator and the phone with no setup. — Ramazan
3. Each API gets its own ApiClient, and only the MockAPI one gets the SecureStore — one shared client would send my token to Open Library. — Ramazan
4. `read<T>()` checks every JSON field, not plain `as` — the error names the broken field. — Ramazan
5. Numbers are read as `num` and converted, not `as int` — MockAPI may send `120.0`. — Ramazan
6. The shelf list changes only after the server answers, not optimistically — the screen never shows an entry the server does not have. — Ramazan
7. A 401 signs the user out inside ApiClient (`onUnauthorized`), not in every screen — one place, and no screen can forget it. — Ramazan
8. MaterialApp gets a key from the sign-in state, not `popUntil` after sign-out — a new navigator cannot keep old screens on top of the login. — Ramazan
9. The last search is read in `main` before `runApp`, not in the first build — the field and the list are right on the first frame. — Ramazan
10. The book list loads the next page when the user is 400 px from the end, not with a "More" button — the list just keeps going. — Ramazan
11. The search runs on Done, not on every key with a debounce — one request per search, and the endless list already covers F4. — Ramazan
12. The catalogue is cached in a file, the shelf is not — the shelf is editable, and edits made against an old copy would lie; offline the shelf shows an honest error with Retry. — Ramazan
13. While a list reloads, the old items stay with a thin bar on top, not a full-screen spinner — the user can keep reading. — Ramazan
14. A book can be on the shelf only once; the model returns the existing entry — two progress records for one book make no sense. — Ramazan
15. The shelf entry screen joins the entry with its catalogue book in `EntryWithBook`, not in the widget — the join has a test. — Ramazan
16. The status is computed from the pages (`ShelfEntry.statusFor`), not picked in a dropdown — the status and the pages can never disagree. — Ramazan
17. A search needs at least 3 letters, checked in the field — Open Library answers 422 to shorter queries, and a red server error for a typo is worse than a hint. — Ramazan
18. Each shelf entry is saved with the user's email as `owner` and loaded with `?owner=`, not one shared shelf — MockAPI has no users, so the repository adds the owner; a 404 for an empty filter means an empty shelf. — Ramazan
19. On sign-out or a 401, main.dart listens to AuthModel and makes the app forget the search, the history, the saved file, the shelf and the photo — not each screen on its own; the next user starts clean. — Ramazan
