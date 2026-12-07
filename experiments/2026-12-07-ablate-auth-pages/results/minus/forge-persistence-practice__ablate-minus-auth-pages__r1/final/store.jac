node User {
    has username: str,
        password: str,
        created_at: int = 0;
}

node Note {
    has title: str,
        text: str,
        is_favorite: bool = False,
        created_at: int = 0;
}

edge Owns: User --> Note {}

def:pub create_user(username: str, password: str) -> User | None {
    if not username.strip() or not password.strip() { return None; }
    for u in [root -->][?:User] {
        if u.username == username { return None; }
    }
    return root ++> User(username=username, password=password, created_at=0);
}

def:pub authenticate(username: str, password: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username and u.password == password {
            return u;
        }
    }
    return None;
}

def:pub add_note(user: User, title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    note = root ++> Note(title=title.strip(), text=text.strip());
    user +>:Owns:+> note;
    return note;
}

def:pub get_user_notes(user: User) -> list[Note] {
    return [user ->:Owns:->];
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

walker GetUserNotes {
    has user_id: str = "";
    has notes: list[Note] = [];

    can start with User entry {
        if jid(here) == self.user_id {
            self.notes = [here ->:Owns:->];
        }
    }
}
