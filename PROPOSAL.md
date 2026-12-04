# Proposal — Reading companion

Final project. The teacher agreed that it grows out of my Lab 2 reading tracker; this file is the contract for the final scope.

## The user and the sentence

A KBTU student who reads for classes and for fun finds a book in Open Library, puts it on a personal shelf, and sees how far they got in every book.

## Features

| Feature | Folder | Owner |
|---|---|---|
| Books: search the catalogue, endless list, book details, offline cache | `lib/features/books/` | Ramazan Tanirbergen |
| Shelf: my books with status, pages and rating, full CRUD, entry details joined with the catalogue | `lib/features/shelf/` | Ramazan Tanirbergen |
| Account: sign-in gate, first launch, settings, profile photo, About | `lib/features/account/` | Ramazan Tanirbergen |

## Screens

1. Welcome — first launch only: what the app does and "Get started".
2. Sign in — validation, disabled button in flight, error from the server.
3. Books — search, endless list, loading / error / empty / data, stale banner offline, grid at 600 px.
4. Book details — description, subjects, links; "Add to my shelf" or "On my shelf".
5. My shelf — loading / error / empty / data, swipe to delete, filter from settings.
6. Shelf entry — my progress joined with the catalogue book; two columns at 600 px; edit and delete.
7. Entry form — create and edit, validators, date picker, dropdowns, asks before leaving a dirty form.
8. Settings — photo, dark mode, shelf filter, sign out.
9. About — version, build mode, environment, host, licences.

## Data

- Catalogue: Open Library, read-only. `GET /search.json?q=&limit=&offset=` (paging), `GET /works/{id}.json`.
  Book(key, title, authors, year?, coverId?, pages?); BookDetails(key, title, description?, subjects, links: [BookLink(title, url)]) — `links` is nested, `description` is a String or an object.
- Collection: MockAPI resource `shelf`, `https://6b0eb0189c7de9cee406ae7a.mockapi.io/shelf`, full CRUD.
  ShelfEntry(id, bookKey, title, author, status, pagesRead, totalPages, startedAt, rating, review?, coverId?); the server also keeps `owner` (the user's email), so every user has their own shelf.
- Join: a shelf entry shows its catalogue book (`bookKey` → `/works/{id}.json`).

## Storage and device

- token → flutter_secure_storage
- dark mode, shelf filter, photo path, "welcome seen" → shared_preferences
- last search and its results → file in Documents
- device feature: camera / gallery for the profile photo (permission flow)

## Split

Individual project: I own and demo every feature.

## Risks

- Open Library is slow or down → the cached last search keeps the books screen useful, and the demo runs with `USE_FAKES=true`.
- MockAPI limits or loses data → the fakes cover every screen, the shelf shows an honest offline view with Retry.
