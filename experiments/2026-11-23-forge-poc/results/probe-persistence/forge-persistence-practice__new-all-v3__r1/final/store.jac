node User {
    has email: str,
        password_hash: str;
}

node Note {
    has title: str,
        text: str,
        favorite: bool = False;
}

def:priv hash_password(password: str) -> str {
    h = hash(password);
    return str(h);
}

def:pub signup(email: str, password: str) -> User | None {
    if not email.strip() or not password.strip() { return None; }

    for u in [root -->][?:User] {
        if u.email == email { return None; }
    }

    new_user: User = root ++> User(
        email=email.strip(),
        password_hash=hash_password(password)
    );
    return new_user;
}

def:pub login(email: str, password: str) -> User | None {
    for u in [root -->][?:User] {
        if u.email == email and u.password_hash == hash_password(password) {
            return u;
        }
    }
    return None;
}

def:pub get_user_by_id(user_id: str) -> User | None {
    for u in [root -->][?:User] {
        if jid(u) == user_id { return u; }
    }
    return None;
}

def:pub add_note(user_id: str, title: str, text: str) -> Note | None {
    user = get_user_by_id(user_id);
    if not user { return None; }
    if not title.strip() { return None; }

    new_note: Note = user ++> Note(
        title=title.strip(),
        text=text.strip()
    );
    return new_note;
}

def:pub get_user_notes(user_id: str) -> list[Note] {
    user = get_user_by_id(user_id);
    if not user { return []; }
    return [user -->][?:Note];
}

def:pub get_note(user_id: str, note_id: str) -> Note | None {
    for n in get_user_notes(user_id) {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def:pub update_note(user_id: str, note_id: str, title: str, text: str) -> Note | None {
    note = get_note(user_id, note_id);
    if not note { return None; }
    if not title.strip() { return None; }

    note.title = title.strip();
    note.text = text.strip();
    return note;
}

def:pub toggle_favorite(user_id: str, note_id: str) -> Note | None {
    note = get_note(user_id, note_id);
    if not note { return None; }

    note.favorite = not note.favorite;
    return note;
}

def:pub delete_note(user_id: str, note_id: str) -> bool {
    note = get_note(user_id, note_id);
    if not note { return False; }

    del note;
    return True;
}
