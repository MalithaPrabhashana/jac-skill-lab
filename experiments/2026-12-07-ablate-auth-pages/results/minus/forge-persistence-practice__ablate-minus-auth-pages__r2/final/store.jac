node User {
    has email: str,
        password_hash: str,
        name: str = "";
}

node Note {
    has title: str,
        text: str,
        is_favorite: bool = False;
}

edge Owns: User --> Note {}

def:priv find_user_by_email(email: str) -> User | None {
    for user in [root -->][?:User] {
        if user.email == email { return user; }
    }
    return None;
}

def:priv find_user_by_id(user_id: str) -> User | None {
    for user in [root -->][?:User] {
        if jid(user) == user_id { return user; }
    }
    return None;
}

def:priv find_note_by_id(user: User, note_id: str) -> Note | None {
    for note in [user -->][?:Note] {
        if jid(note) == note_id { return note; }
    }
    return None;
}

def:pub signup(email: str, password: str, name: str = "") -> str | None {
    if not email.strip() or not password.strip() {
        return None;
    }

    if find_user_by_email(email) is not None {
        return None;
    }

    password_hash = str(hash(password + "salt"));
    user = User(email=email.strip(), password_hash=password_hash, name=name.strip());
    root ++> user;

    return jid(user);
}

def:pub login(email: str, password: str) -> str | None {
    if not email.strip() or not password.strip() {
        return None;
    }

    user = find_user_by_email(email);
    if user is None {
        return None;
    }

    password_hash = str(hash(password + "salt"));
    if user.password_hash == password_hash {
        return jid(user);
    }

    return None;
}

def:pub get_user_name(user_id: str) -> str {
    user = find_user_by_id(user_id);
    if user is None { return ""; }
    return user.name;
}

def:pub add_note(user_id: str, title: str, text: str) -> str | None {
    if not title.strip() or not text.strip() { return None; }

    user = find_user_by_id(user_id);
    if user is None { return None; }

    note = Note(title=title.strip(), text=text.strip());
    user ++> note;

    return jid(note);
}

def:pub list_notes(user_id: str) -> list[Note] {
    user = find_user_by_id(user_id);
    if user is None { return []; }

    return [user -->][?:Note];
}

def:pub update_note(user_id: str, note_id: str, title: str = "", text: str = "") -> bool {
    user = find_user_by_id(user_id);
    if user is None { return False; }

    note = find_note_by_id(user, note_id);
    if note is None { return False; }

    if title.strip() { note.title = title.strip(); }
    if text.strip() { note.text = text.strip(); }

    return True;
}

def:pub toggle_favorite(user_id: str, note_id: str) -> bool {
    user = find_user_by_id(user_id);
    if user is None { return False; }

    note = find_note_by_id(user, note_id);
    if note is None { return False; }

    note.is_favorite = not note.is_favorite;
    return True;
}

def:pub delete_note(user_id: str, note_id: str) -> bool {
    user = find_user_by_id(user_id);
    if user is None { return False; }

    note = find_note_by_id(user, note_id);
    if note is None { return False; }

    del note;
    return True;
}

def:pub get_note(user_id: str, note_id: str) -> Note | None {
    user = find_user_by_id(user_id);
    if user is None { return None; }

    return find_note_by_id(user, note_id);
}
