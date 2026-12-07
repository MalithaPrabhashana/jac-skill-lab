node User {
    has username: str,
        password_hash: str;
}

node Note {
    has title: str,
        text: str,
        favorite: bool = False;
}

edge Owns: User --> Note {}

def:pub create_user(username: str, password: str) -> User | None {
    if not username.strip() or not password.strip() { return None; }
    for u in [root -->][?:User] {
        if u.username == username { return None; }
    }
    h = f"hash:{password}";
    u = User(username=username, password_hash=h);
    root ++> u;
    return u;
}

def:pub login_user(username: str, password: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username {
            if u.password_hash == f"hash:{password}" { return u; }
        }
    }
    return None;
}

def:pub add_note(user_id: str, title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            n = Note(title=title.strip(), text=text.strip());
            root ++> n;
            u +>:Owns:+> n;
            return n;
        }
    }
    return None;
}

def:pub list_notes(user_id: str) -> list[Note] {
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            return [u ->:Owns:->];
        }
    }
    return [];
}

def:pub update_note(note_id: str, title: str, text: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.text = text.strip();
            return True;
        }
    }
    return False;
}

def:pub toggle_favorite(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.favorite = not n.favorite;
            return True;
        }
    }
    return False;
}

def:pub delete_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}
