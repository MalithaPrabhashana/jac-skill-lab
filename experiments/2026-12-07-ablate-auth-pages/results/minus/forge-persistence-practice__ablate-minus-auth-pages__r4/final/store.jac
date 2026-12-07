node User {
    has email: str,
        password: str;
}

node Note {
    has title: str,
        text: str,
        favorite: bool = False;
}

edge OwnsNote: User --> Note {}

def:pub signup(email: str, password: str) -> str | None {
    if not email.strip() or not password.strip() { return None; }
    for u in [root -->][?:User] {
        if u.email == email { return None; }
    }
    user = User(email=email.strip(), password=password.strip());
    root ++> user;
    return jid(user);
}

def:pub login(email: str, password: str) -> str | None {
    if not email.strip() or not password.strip() { return None; }
    for u in [root -->][?:User] {
        if u.email == email and u.password == password {
            return jid(u);
        }
    }
    return None;
}

def get_user(user_id: str) -> User | None {
    for u in [root -->][?:User] {
        if jid(u) == user_id { return u; }
    }
    return None;
}

def:pub add_note(user_id: str, title: str, text: str) -> str | None {
    user = get_user(user_id);
    if user is None { return None; }
    if not title.strip() or not text.strip() { return None; }
    note = Note(title=title.strip(), text=text.strip());
    user +>:OwnsNote:+> note;
    return jid(note);
}

def:pub get_notes(user_id: str) -> list[Note] {
    user = get_user(user_id);
    if user is None { return []; }
    return [user ->:OwnsNote:->];
}

def:pub update_note(user_id: str, note_id: str, title: str, text: str) -> bool {
    user = get_user(user_id);
    if user is None { return False; }
    for n in [user ->:OwnsNote:->] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.text = text.strip();
            return True;
        }
    }
    return False;
}

def:pub toggle_favorite(user_id: str, note_id: str) -> bool {
    user = get_user(user_id);
    if user is None { return False; }
    for n in [user ->:OwnsNote:->] {
        if jid(n) == note_id {
            n.favorite = not n.favorite;
            return True;
        }
    }
    return False;
}

def:pub delete_note(user_id: str, note_id: str) -> bool {
    user = get_user(user_id);
    if user is None { return False; }
    for n in [user ->:OwnsNote:->] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_note_detail(user_id: str, note_id: str) -> Note | None {
    user = get_user(user_id);
    if user is None { return None; }
    for n in [user ->:OwnsNote:->] {
        if jid(n) == note_id { return n; }
    }
    return None;
}
