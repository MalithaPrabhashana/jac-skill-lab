import from models.user { User }
import from models.note { Note }

glob current_user: User | None = None;

def _hash_password(password: str) -> str {
    h = 0;
    for c in password {
        h = ((h << 5) - h) + ord(c);
        h = h & h;
    }
    return str(abs(h));
}

def _verify_password(password: str, hash: str) -> bool {
    return _hash_password(password) == hash;
}

def:pub signup(username: str, password: str) -> bool {
    if not username.strip() or not password.strip() { return False; }
    for u in [root -->][?:User] {
        if u.username == username { return False; }
    }
    root ++> User(username=username.strip(), password_hash=_hash_password(password));
    return True;
}

def:pub login(username: str, password: str) -> bool {
    for u in [root -->][?:User] {
        if u.username == username and _verify_password(password, u.password_hash) {
            current_user = u;
            return True;
        }
    }
    return False;
}

def:pub logout {
    current_user = None;
}

def:pub get_current_user -> User | None {
    return current_user;
}

def:pub add_note(title: str, content: str) -> Note | None {
    if current_user is None or not title.strip() { return None; }
    note = root ++> Note(title=title.strip(), content=content);
    current_user ++> note;
    return note;
}

def:pub update_note(note_id: str, title: str, content: str) -> bool {
    if current_user is None { return False; }
    for n in [current_user -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.content = content;
            return True;
        }
    }
    return False;
}

def:pub delete_note(note_id: str) -> bool {
    if current_user is None { return False; }
    for n in [current_user -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_note_by_id(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def:pub list_user_notes -> list[Note] {
    if current_user is None { return []; }
    return [current_user -->][?:Note];
}

def:pub link_notes(from_id: str, to_id: str) -> bool {
    if current_user is None { return False; }
    from_note = get_note_by_id(from_id);
    to_note = get_note_by_id(to_id);
    if from_note is None or to_note is None { return False; }
    from_note ++> to_note;
    return True;
}

def:pub unlink_notes(from_id: str, to_id: str) -> bool {
    if current_user is None { return False; }
    from_note = get_note_by_id(from_id);
    if from_note is None { return False; }
    for n in [from_note -->][?:Note] {
        if jid(n) == to_id {
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_related_notes(note_id: str) -> list[Note] {
    note = get_note_by_id(note_id);
    if note is None { return []; }
    related = [n for n in [note -->][?:Note] if jid(n) != note_id];
    return related;
}
