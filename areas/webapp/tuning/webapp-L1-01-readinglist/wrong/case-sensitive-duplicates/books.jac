node Book {
    has title: str,
        done: bool = False;
}

def find_book(title: str) -> Book | None {
    key = title.strip().lower();
    for b in [root -->][?:Book] {
        if b.title == title.strip() { return b; }
    }
    return None;
}

def:pub add_book(title: str) -> Book | None {
    name = title.strip();
    if not name or find_book(name) is not None { return None; }
    return root ++> Book(title=name);
}

def:pub list_books -> list[Book] {
    return [root -->][?:Book];
}

def:pub finish_book(title: str) -> bool {
    b = find_book(title);
    if b is None { return False; }
    b.done = True;
    return True;
}
