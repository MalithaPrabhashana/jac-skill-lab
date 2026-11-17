import from models.book { Book }


obj Catalog {
    has books: dict[str, Book] = {};

    def add_book(book: Book) {
        self.books[book.isbn] = book;
    }

    def find_by_isbn(isbn: str) -> Book | None {
        return self.books.get(isbn);
    }

    def list_available -> list[Book] {
        return [b for b in self.books.values() if b.available];
    }
}
