import os;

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

def simple_hash(s: str) -> str {
    result = 0;
    for ch in s {
        result = (result * 31 + ord(ch)) % 1000000;
    }
    return str(result);
}

def:pub get_or_create_user_root {
    users = [root -->][?:User];
    if len(users) == 0 {
        root ++> User(username="__root__", password_hash="");
    }
}

def:pub register(username: str, password: str) -> User | None {
    get_or_create_user_root();
    for u in [root -->][?:User] {
        if u.username == username {
            return None;
        }
    }
    hashed = simple_hash(password);
    return root ++> User(username=username, password_hash=hashed);
}

def:pub login(username: str, password: str) -> User | None {
    hashed = simple_hash(password);
    for u in [root -->][?:User] {
        if u.username == username and u.password_hash == hashed {
            return u;
        }
    }
    return None;
}

def:pub get_user(username: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username {
            return u;
        }
    }
    return None;
}

def:pub add_note(user: User, title: str, text: str) -> Note {
    import time;
    now = int(time.time());
    note = Note(title=title, text=text, created_at=now, updated_at=now);
    user +>:Owns:+> note;
    return note;
}

def:pub get_user_notes(user: User) -> list[Note] {
    notes = [user ->:Owns:->];
    return sorted(notes, key=lambda (n: Note) -> int { return -n.updated_at; });
}

def:pub update_note(note: Note, title: str, text: str) {
    import time;
    note.title = title;
    note.text = text;
    note.updated_at = int(time.time());
}

def:pub toggle_favorite(note: Note) {
    note.is_favorite = not note.is_favorite;
}

def:pub delete_note(note: Note) {
    del note;
}

def:pub find_note_by_id(user: User, note_id: str) -> Note | None {
    for n in [user ->:Owns:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}
