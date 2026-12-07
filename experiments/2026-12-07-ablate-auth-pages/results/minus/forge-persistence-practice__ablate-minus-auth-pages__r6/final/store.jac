import os;

node User {
    has username: str,
        password_hash: str,
        created: int;
}

node Note {
    has title: str,
        text: str,
        created: int,
        updated: int,
        is_favorite: bool = False;
}

edge Owns: User --> Note {}

def hash_password(password: str) -> str {
    import hashlib;
    return hashlib.sha256(password.encode()).hexdigest();
}

def:pub signup(username: str, password: str) -> User | None {
    if not username.strip() or not password.strip() { return None; }

    for u in [root -->][?:User] {
        if u.username == username { return None; }
    }

    import time;
    user = User(
        username=username,
        password_hash=hash_password(password),
        created=int(time.time())
    );
    root ++> user;
    return user;
}

def:pub login(username: str, password: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username and u.password_hash == hash_password(password) {
            return u;
        }
    }
    return None;
}

def:pub get_user(user_id: str) -> User | None {
    for u in [root -->][?:User] {
        if jid(u) == user_id { return u; }
    }
    return None;
}

def:pub add_note(user_id: str, title: str, text: str) -> dict[str, str] | None {
    if not user_id.strip() or not title.strip() or not text.strip() { return None; }

    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return None; }

    import time;
    now = int(time.time());
    note = Note(title=title, text=text, created=now, updated=now);
    user +>:Owns:+> note;

    return {"id": jid(note), "title": note.title, "text": note.text, "is_favorite": str(note.is_favorite), "created": str(note.created), "updated": str(note.updated)};
}

def:pub list_notes(user_id: str) -> list[dict[str, str]] {
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return []; }

    notes: list[dict[str, str]] = [];
    for note in [user ->:Owns:->] {
        notes.append({
            "id": jid(note),
            "title": note.title,
            "text": note.text,
            "is_favorite": str(note.is_favorite),
            "created": str(note.created),
            "updated": str(note.updated)
        });
    }
    return notes;
}

def:pub update_note(user_id: str, note_id: str, title: str, text: str) -> bool {
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return False; }

    for note in [user ->:Owns:->] {
        if jid(note) == note_id {
            if title.strip() { note.title = title; }
            if text.strip() { note.text = text; }
            import time;
            note.updated = int(time.time());
            return True;
        }
    }
    return False;
}

def:pub toggle_favorite(user_id: str, note_id: str) -> bool {
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return False; }

    for note in [user ->:Owns:->] {
        if jid(note) == note_id {
            note.is_favorite = not note.is_favorite;
            return True;
        }
    }
    return False;
}

def:pub delete_note(user_id: str, note_id: str) -> bool {
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return False; }

    for note in [user ->:Owns:->] {
        if jid(note) == note_id {
            del note;
            return True;
        }
    }
    return False;
}
