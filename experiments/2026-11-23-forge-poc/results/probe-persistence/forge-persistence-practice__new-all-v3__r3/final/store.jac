node User {
    has username: str,
        password: str;
}

node Note {
    has title: str,
        text: str,
        is_favorite: bool = False;
}

def:pub signup(username: str, password: str) -> bool {
    for u in [root -->][?:User] {
        if u.username == username { return False; }
    }
    if not username.strip() or not password.strip() { return False; }
    root ++> User(username=username, password=password);
    return True;
}

def:pub login(username: str, password: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username and u.password == password {
            return u;
        }
    }
    return None;
}

def:pub get_user_notes(user: User) -> list[Note] {
    return [user -->][?:Note];
}

def:pub add_note(user: User, title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    note = Note(title=title.strip(), text=text.strip());
    user ++> note;
    return note;
}

def:pub update_note(note: Note, title: str, text: str) -> bool {
    if not title.strip() or not text.strip() { return False; }
    note.title = title.strip();
    note.text = text.strip();
    return True;
}

def:pub toggle_favorite(note: Note) -> bool {
    note.is_favorite = not note.is_favorite;
    return note.is_favorite;
}

def:pub delete_note(note: Note) -> bool {
    del note;
    return True;
}
