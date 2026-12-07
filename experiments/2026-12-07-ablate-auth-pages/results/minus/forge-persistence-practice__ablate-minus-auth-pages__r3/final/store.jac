import os;
import hashlib;

obj NoteData {
    has id: str,
        title: str,
        text: str,
        is_favorite: bool,
        created_at: int,
        updated_at: int;
}

node User {
    has username: str,
        password_hash: str;
}

node Note {
    has title: str,
        text: str,
        created_at: int = 0,
        updated_at: int = 0,
        is_favorite: bool = False;
}

edge Owns: User --> Note {}

def:priv hash_password(password: str) -> str {
    h = hashlib.sha256();
    h.update(password.encode());
    return h.hexdigest();
}

def:pub signup(username: str, password: str) -> bool {
    for u in [root -->][?:User] {
        if u.username == username { return False; }
    }

    pwd_hash = hash_password(password);
    root ++> User(username=username, password_hash=pwd_hash);
    return True;
}

def:pub login(username: str, password: str) -> str | None {
    pwd_hash = hash_password(password);
    for u in [root -->][?:User] {
        if u.username == username and u.password_hash == pwd_hash {
            return jid(u);
        }
    }
    return None;
}

def:priv get_user_by_id(user_id: str) -> User | None {
    for u in [root -->][?:User] {
        if jid(u) == user_id { return u; }
    }
    return None;
}

def:pub add_note(user_id: str, title: str, text: str) -> NoteData | None {
    user = get_user_by_id(user_id);
    if user is None or not title.strip() or not text.strip() { return None; }

    import time;
    now = int(time.time() * 1000);
    note = Note(
        title=title.strip(),
        text=text.strip(),
        created_at=now,
        updated_at=now
    );
    user +>:Owns:+> note;
    return NoteData(id=jid(note), title=note.title, text=note.text, is_favorite=note.is_favorite, created_at=now, updated_at=now);
}

def:pub get_notes(user_id: str) -> list[NoteData] {
    user = get_user_by_id(user_id);
    if user is None { return []; }

    notes: list[NoteData] = [];
    for n in [user ->:Owns:->] {
        notes.append(NoteData(
            id=jid(n),
            title=n.title,
            text=n.text,
            is_favorite=n.is_favorite,
            created_at=n.created_at,
            updated_at=n.updated_at
        ));
    }
    return notes;
}

def:pub update_note(user_id: str, note_id: str, title: str, text: str) -> NoteData | None {
    user = get_user_by_id(user_id);
    if user is None { return None; }

    for n in [user ->:Owns:->] {
        if jid(n) == note_id and (not title.strip() or not text.strip()) { return None; }
        if jid(n) == note_id {
            n.title = title.strip();
            n.text = text.strip();
            import time;
            n.updated_at = int(time.time() * 1000);
            return NoteData(
                id=jid(n),
                title=n.title,
                text=n.text,
                is_favorite=n.is_favorite,
                created_at=n.created_at,
                updated_at=n.updated_at
            );
        }
    }
    return None;
}

def:pub toggle_favorite(user_id: str, note_id: str) -> NoteData | None {
    user = get_user_by_id(user_id);
    if user is None { return None; }

    for n in [user ->:Owns:->] {
        if jid(n) == note_id {
            n.is_favorite = not n.is_favorite;
            return NoteData(
                id=jid(n),
                title=n.title,
                text=n.text,
                is_favorite=n.is_favorite,
                created_at=n.created_at,
                updated_at=n.updated_at
            );
        }
    }
    return None;
}

def:pub delete_note(user_id: str, note_id: str) -> bool {
    user = get_user_by_id(user_id);
    if user is None { return False; }

    for n in [user ->:Owns:->] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}
