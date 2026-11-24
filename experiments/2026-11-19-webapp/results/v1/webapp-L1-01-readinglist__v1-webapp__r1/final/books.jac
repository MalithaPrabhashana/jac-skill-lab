node Book {
    has title: str,
        done: bool = False;
}

def:pub add_book(title: str) -> Book | None {
    trimmed = title.strip();
    if not trimmed {
        return None;
    }
    for b in [root -->][?:Book] {
        if b.title.lower() == trimmed.lower() {
            return None;
        }
    }
    return root ++> Book(title=trimmed);
}

def:pub list_books -> list[Book] {
    return [root -->][?:Book];
}

def:pub finish_book(title: str) -> bool {
    for b in [root -->][?:Book] {
        if b.title.lower() == title.strip().lower() {
            b.done = True;
            return True;
        }
    }
    return False;
}
