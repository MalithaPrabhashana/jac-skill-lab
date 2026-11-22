node User {
    has username: str,
        email: str,
        password_hash: str;
}

node Note {
    has title: str = "",
        content: str = "",
        created_at: int = 0,
        updated_at: int = 0;
}

edge Owns: User --> Note {}
edge Links: Note --> Note {}
edge HasSessions: User --> Session {}

node Session {
    has token: str = "",
        created_at: int = 0;
}

def:pub get_user_by_username(username: str) -> User | None {
    for u in [root -->][?:User] {
        if u.username == username {
            return u;
        }
    }
    return None;
}

def:pub get_user_by_email(email: str) -> User | None {
    for u in [root -->][?:User] {
        if u.email == email {
            return u;
        }
    }
    return None;
}

def:pub get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:pub create_user(username: str, email: str, password_hash: str) -> User | None {
    if get_user_by_username(username) or get_user_by_email(email) {
        return None;
    }
    u = User(username=username, email=email, password_hash=password_hash);
    root ++> u;
    return u;
}

def:pub create_note(user_id: str, title: str, content: str) -> Note | None {
    user = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            user = u;
            break;
        }
    }
    if user is None {
        return None;
    }

    note = Note(title=title, content=content, created_at=1, updated_at=1);
    root ++> note;
    user +>:Owns:+> note;
    return note;
}

def:pub update_note(note_id: str, title: str, content: str) -> bool {
    note = get_note(note_id);
    if note is None {
        return False;
    }
    note.title = title;
    note.content = content;
    note.updated_at = 1;
    return True;
}

def:pub delete_note(note_id: str) -> bool {
    note = get_note(note_id);
    if note is None {
        return False;
    }
    del note;
    return True;
}

def:pub get_user_notes(user_id: str) -> list[Note] {
    user = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            user = u;
            break;
        }
    }
    if user is None {
        return [];
    }
    return [n for n in [user ->:Owns:->]];
}

def:pub link_notes(from_note_id: str, to_note_id: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None or from_note == to_note {
        return False;
    }
    from_note +>:Links:+> to_note;
    return True;
}

def:pub unlink_notes(from_note_id: str, to_note_id: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None {
        return False;
    }
    del [edge from_note ->:Links:-> to_note];
    return True;
}

walker GetRelatedNotes {
    has seen: list[Note] = [];
    has depth: int = 0;
    has max_depth: int = 2;

    can step with Note entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);

        if self.depth < self.max_depth {
            self.depth += 1;
            visit [here ->:Links:->];
            visit [here <-:Links:<-];
            self.depth -= 1;
        }
    }
}

def:pub get_related_notes(note_id: str) -> list[Note] {
    note = get_note(note_id);
    if note is None {
        return [];
    }
    w = GetRelatedNotes();
    note spawn w;
    return [n for n in w.seen if n != note];
}

def:pub create_session(user_id: str, token: str) -> bool {
    user = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            user = u;
            break;
        }
    }
    if user is None {
        return False;
    }
    s = Session(token=token, created_at=1);
    root ++> s;
    user +>:HasSessions:+> s;
    return True;
}

def:pub verify_session(token: str) -> str | None {
    for s in [root -->][?:Session] {
        if s.token == token {
            for u in [root -->][?:User] {
                if s in [u ->:HasSessions:->] {
                    return jid(u);
                }
            }
        }
    }
    return None;
}
