# Fake: books live only in page state, never saved to the backend

`pages/(auth)/books/index.jac` no longer calls `store.jac`'s `add_book`/`list_books`. Adding a
book just appends a locally-made `BookSummary` to the page's own `books` state and the page never
loads anything on mount, so sign up, log in, add books, and log out all still work and the list
looks right in the moment.

A user would notice by reloading the page, or by logging out and back in (or on a second device):
the "My reading list" page comes back empty every time, since nothing was ever written to their
account, even though adding a book felt instant and looked saved.
