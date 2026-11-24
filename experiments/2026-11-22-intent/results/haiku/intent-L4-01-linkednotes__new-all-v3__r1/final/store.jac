node User {
    has username: str,
        password_hash: str;
}

glob note_counter: int = 0;

node Note {
    has title: str,
        content: str,
        order: int;
}

edge Owns: User --> Note {}
edge Links: Note --> Note {}

def:pub create_user(username: str, password: str) -> User | None {
    if not username.strip() or not password.strip() { return None; }
    for user in [root -->][?:User] {
        if user.username == username { return None; }
    }
    return root ++> User(username=username, password_hash=password);
}

def:pub get_user(username: str) -> User | None {
    for user in [root -->][?:User] {
        if user.username == username { return user; }
    }
    return None;
}

def:pub verify_user(username: str, password: str) -> bool {
    user = get_user(username);
    if user is None { return False; }
    return user.password_hash == password;
}

def:pub create_note(user_id: str, title: str, content: str) -> Note | None {
    if not title.strip() or not content.strip() { return None; }
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return None; }
    note = root ++> Note(title=title, content=content, order=note_counter);
    note_counter = note_counter + 1;
    user +>:Owns:+> note;
    return note;
}

def:pub get_user_notes(user_id: str) -> list[Note] {
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return []; }
    return [note for note in [user ->:Owns:->]];
}

def:pub get_note(note_id: str) -> Note | None {
    for note in [root -->][?:Note] {
        if jid(note) == note_id { return note; }
    }
    return None;
}

def:pub update_note(note_id: str, title: str, content: str) -> bool {
    note = get_note(note_id);
    if note is None { return False; }
    note.title = title;
    note.content = content;
    return True;
}

def:pub delete_note(note_id: str, user_id: str) -> bool {
    note = get_note(note_id);
    if note is None { return False; }
    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id { user = u; break; }
    }
    if user is None { return False; }
    for edge_conn in [user ->:Owns:->] {
        if jid(edge_conn) == note_id {
            del note;
            return True;
        }
    }
    return False;
}

def:pub link_notes(from_note_id: str, to_note_id: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None { return False; }
    if from_note_id == to_note_id { return False; }
    for existing in [from_note ->:Links:->] {
        if jid(existing) == to_note_id { return False; }
    }
    from_note +>:Links:+> to_note;
    return True;
}

def:pub unlink_notes(from_note_id: str, to_note_id: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None { return False; }
    target_note = get_note(to_note_id);
    if target_note is None { return False; }
    del [edge from_note ->:Links:-> target_note];
    return True;
}

walker GetRelatedNotes {
    has seen_notes: set[str] = set(),
        related: list[Note] = [],
        max_depth: int = 3;

    can step with Note entry {
        node_id = jid(here);
        if node_id in self.seen_notes or self.max_depth == 0 { skip; }
        self.seen_notes.add(node_id);
        if len(self.seen_notes) > 1 { self.related.append(here); }
        self.max_depth = self.max_depth - 1;
        visit [here ->:Links:->];
        visit [here <-:Links:<-];
    }
}

def:pub get_related_notes(note_id: str) -> list[Note] {
    note = get_note(note_id);
    if note is None { return []; }
    w = GetRelatedNotes(max_depth=3);
    note spawn w;
    return w.related;
}

def:pub get_all_notes -> list[Note] {
    all_notes: list[Note] = [];
    for user in [root -->][?:User] {
        for note in [user ->:Owns:->] {
            all_notes.append(note);
        }
    }
    return all_notes;
}
