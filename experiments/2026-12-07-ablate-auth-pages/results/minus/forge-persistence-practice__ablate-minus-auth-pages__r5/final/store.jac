node User {
    has email: str,
        password_hash: str;
}

node Note {
    has title: str,
        text: str,
        favorite: bool = False,
        created_at: int = 0,
        updated_at: int = 0;
}

edge Owns: User --> Note {}

def:pub signup(email: str, password: str) -> bool {
    email = email.strip().lower();
    password = password.strip();
    if not email or not password { return False; }
    for u in [root -->][?:User] {
        if u.email == email { return False; }
    }
    root ++> User(email=email, password_hash=password);
    return True;
}

def:pub login(email: str, password: str) -> bool {
    email = email.strip().lower();
    password = password.strip();
    for u in [root -->][?:User] {
        if u.email == email and u.password_hash == password {
            return True;
        }
    }
    return False;
}

def:pub add_note(email: str, title: str, text: str) -> Note | None {
    email = email.strip().lower();
    title = title.strip();
    text = text.strip();
    if not title or not text { return None; }

    user: User | None = None;
    for u in [root -->][?:User] {
        if u.email == email {
            user = u;
            break;
        }
    }
    if user is None { return None; }

    import time;
    now = int(time.time());
    note = Note(title=title, text=text, created_at=now, updated_at=now);
    user +>:Owns:+> note;
    return note;
}

def:pub get_notes(email: str) -> list[Note] {
    email = email.strip().lower();
    for u in [root -->][?:User] {
        if u.email == email {
            return [u ->:Owns:->];
        }
    }
    return [];
}

def:pub update_note(email: str, note_id: str, title: str, text: str) -> bool {
    email = email.strip().lower();
    title = title.strip();
    text = text.strip();
    if not title or not text { return False; }

    for u in [root -->][?:User] {
        if u.email == email {
            for n in [u ->:Owns:->] {
                if jid(n) == note_id {
                    n.title = title;
                    n.text = text;
                    import time;
                    n.updated_at = int(time.time());
                    return True;
                }
            }
        }
    }
    return False;
}

def:pub toggle_favorite(email: str, note_id: str) -> bool {
    email = email.strip().lower();
    for u in [root -->][?:User] {
        if u.email == email {
            for n in [u ->:Owns:->] {
                if jid(n) == note_id {
                    n.favorite = not n.favorite;
                    return True;
                }
            }
        }
    }
    return False;
}

def:pub delete_note(email: str, note_id: str) -> bool {
    email = email.strip().lower();
    for u in [root -->][?:User] {
        if u.email == email {
            for n in [u ->:Owns:->] {
                if jid(n) == note_id {
                    del n;
                    return True;
                }
            }
        }
    }
    return False;
}
