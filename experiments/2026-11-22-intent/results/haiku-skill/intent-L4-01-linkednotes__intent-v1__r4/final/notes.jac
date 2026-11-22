import from models { Note, User, Links }
import time;

def:pub create_note(owner_username: str, title: str, content: str) -> Note | None {
    if not title.strip() or not content.strip() { return None; }
    now = int(time.time() * 1000);
    return root ++> Note(
        title=title.strip(),
        content=content.strip(),
        created_at=now,
        updated_at=now,
        owner=owner_username.lower().strip()
    );
}

def:pub get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:pub list_notes(owner_username: str) -> list[Note] {
    username_lower = owner_username.lower().strip();
    notes = [];
    for n in [root -->][?:Note] {
        if n.owner == username_lower {
            notes.append(n);
        }
    }
    return sorted(notes, key=lambda (n: Note) { return -n.updated_at; });
}

def:pub update_note(note_id: str, title: str, content: str) -> Note | None {
    note = get_note(note_id);
    if note is None { return None; }
    if title.strip() { note.title = title.strip(); }
    if content.strip() { note.content = content.strip(); }
    note.updated_at = int(time.time() * 1000);
    return note;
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

def:pub add_link(from_note_id: str, to_note_id: str, description: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None or from_note_id == to_note_id {
        return False;
    }
    for edge_obj in [edge from_note ->:Links:-> to_note] {
        return False;
    }
    from_note +>:Links(description=description):+> to_note;
    return True;
}

def:pub remove_link(from_note_id: str, to_note_id: str) -> bool {
    from_note = get_note(from_note_id);
    to_note = get_note(to_note_id);
    if from_note is None or to_note is None {
        return False;
    }
    del [edge from_note ->:Links:-> to_note];
    return True;
}
