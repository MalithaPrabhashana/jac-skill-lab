Build a small library lending system in Jac, split into packages:
- `models/book.jac`: `obj Book` (isbn, title, author, available flag).
- `models/member.jac`: `obj Member` (id, name, list of borrowed isbns).
- `services/catalog.jac`: a `Catalog` object that holds books and can add a book, find by isbn, and
  list available books.
- `services/loans.jac`: functions to lend a book to a member and to return it. Lending an unavailable
  book or lending to a member who already has 3 books must raise an error with a clear message.
- `main.jac`: builds a catalog, makes members, lends and returns books, prints what happens, and shows
  one refused loan being caught.

`jac check .` must report no errors and `jac run main.jac` must run.
