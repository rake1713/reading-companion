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
- Sign-in is a fake server behind `AuthRepository` (password `reading2026`); the token goes to secure storage.

## Workflow

- Branches are named `feature/<name>`, one pull request per branch, merged into main by me.
- Nothing goes to main without a pull request.

## Contributions

```
$ git shortlog -sn
    87	Rake17
    34	Ramazan Tanirbergen
```

## Decisions

See [docs/decisions.md](docs/decisions.md).
