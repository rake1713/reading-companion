# Team

Individual project (Lab 2, then the final project that grows out of it): I have no partner, so I own every area. The rules below are the same, only the reviewer is me.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| lib/features/books | Ramazan Tanirbergen | Ramazan Tanirbergen |
| lib/features/shelf | Ramazan Tanirbergen | Ramazan Tanirbergen |
| lib/features/account | Ramazan Tanirbergen | Ramazan Tanirbergen |
| lib/core/api | Ramazan Tanirbergen | Ramazan Tanirbergen |
| lib/core/storage, lib/core/widgets | Ramazan Tanirbergen | Ramazan Tanirbergen |
| test/ | Ramazan Tanirbergen | Ramazan Tanirbergen |
| release (android/, ios/, env/, docs/) | Ramazan Tanirbergen | Ramazan Tanirbergen |

## Backend

- Catalogue: Open Library, read-only, `https://openlibrary.org` (`/search.json`, `/works/{id}.json`).
- Collection: MockAPI, resource `shelf`, `https://6b0eb0189c7de9cee406ae7a.mockapi.io/shelf`.
  GET list, GET by id, POST (201), PUT (200), DELETE (200).
- Postman screenshots of both are in docs/.

## Workflow

- Branches are named `feature/<name>`, one pull request per branch, merged into main by me.
- Nothing goes to main without a pull request.

## Contributions

```
$ git shortlog -sn
    39	Rake17
    10	Ramazan Tanirbergen
```

## Decisions

- Open Library for the catalogue: no API key, nested links. — Ramazan
- MockAPI for the shelf: same URL from the emulator and the phone. — Ramazan
- The token is sent only to MockAPI, never to Open Library. — Ramazan
- Every JSON field is read with `read<T>()`, so errors name the field. — Ramazan
- The list shows what the server returned, not a local guess. — Ramazan
- Search on Done, not on every key. — Ramazan
- The status filter is a setting in shared_preferences. — Ramazan
