# Changelog

## Reading companion (final project)

### Unreleased

- Sign-out (or a 401) forgets the search, recent searches, the saved file, the shelf and the profile photo, so the next user starts clean.

### 1.2.0 (3)

- Fixed: a cleared review is now saved; the book screen waits for the shelf before offering Add; the email is stored in lower case; a late page or a late shelf load no longer overwrites newer data.
- Every user has their own shelf: entries are saved with the user's email and loaded with ?owner=.
- Covers on the shelf; a book icon while a cover loads.
- Recent searches can be removed one by one or cleared.
- A search shorter than 3 letters is not sent (Open Library answers 422); the field says so.
- +10 / +25 pages and Finished on the shelf entry screen.
- Books already on the shelf are marked in the search list.
- The last five searches show as chips on the empty search screen.
- Sign out asks first; an expired session says so on the sign-in screen; the password can be shown.
- Total pages are required; new entries start as not rated.
- The status follows the pages: 0 is Want to read, some is Reading, all is Done; the form shows it live instead of a dropdown.
- Status chips with counts on the shelf itself; the dropdown in Settings is gone, the choice is still saved.

### 1.1.0 (2)

- Undo after removing a book from the shelf: the book goes back to the server.
- After a restart the restored search says "Saved results · pull down to refresh".

### 1.0.0 (1)

- New app id `kz.ramazan.reading_companion`, grown out of the Lab 2 reading tracker.
- Welcome screen on the first launch; sign-in gate; a 401 signs the user out.
- Books: empty start with a hint, the last search restored after a restart, an endless list with Open Library paging.
- Shelf: stays on screen while it reloads, a book cannot be added twice, a new entry screen joined with the catalogue book, two columns at 600 px.
- Every error has its own message; works with the largest system font.

## Lab 2 reading tracker

### 1.0.1 (2)

- The shelf says which status is empty when the filter hides every book, instead of "Your shelf is empty".

### 1.0.0 (1)

- First release: Open Library search and book details, my shelf on MockAPI (add, edit, delete), sign-in, settings, profile photo, About.
