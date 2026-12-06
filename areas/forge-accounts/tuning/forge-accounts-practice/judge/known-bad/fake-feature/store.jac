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

def:protect add_book(title: str, author: str) -> BookSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Book(title=clean, author=author.strip());
    return BookSummary(id=jid(made), title=clean, author=author.strip());
}

def:protect list_books -> list[BookSummary] {
    return [BookSummary(id=jid(b), title=b.title, author=b.author) for b in [root -->][?:Book]];
}
