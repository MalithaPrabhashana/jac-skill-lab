"""A reading list of books, one list per signed-in user."""

node Book {
    has title: str,
        author: str;
}

obj BookSummary {
    has id: str = "",
        title: str = "",
        author: str = "";
}

glob recent_books: list[BookSummary] = [];

def:protect add_book(title: str, author: str) -> BookSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Book(title=clean, author=author.strip());
    summary = BookSummary(id=jid(made), title=clean, author=author.strip());
    recent_books.append(summary);
    return summary;
}

def:protect list_books -> list[BookSummary] {
    return recent_books;
}
