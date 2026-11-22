import from .models { Note, NoteLink }

def:protect create_note(title: str, content: str) -> Note | None {
    if not title.strip() or not content.strip() { return None; }
    now: int = 0;
    return root ++> Note(title=title.strip(), content=content.strip(), created_at=now, updated_at=now);
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect update_note(note_id: str, title: str, content: str) -> Note | None {
    note = get_note(note_id);
    if note is None { return None; }
    note.title = title.strip();
    note.content = content.strip();
    return note;
}

def:protect delete_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:protect link_notes(from_id: str, to_id: str, description: str = "") -> bool {
    from_note = get_note(from_id);
    to_note = get_note(to_id);
    if from_note is None or to_note is None or from_id == to_id { return False; }
    targets = [from_note ->:NoteLink:->];
    for t in targets {
        if jid(t) == to_id { return False; }
    }
    from_note +>:NoteLink(description=description):+> to_note;
    return True;
}

def:protect unlink_notes(from_id: str, to_id: str) -> bool {
    return False;
}

def:protect get_links(note_id: str) -> list[tuple[Note, str]] {
    note = get_note(note_id);
    if note is None { return []; }
    result: list[tuple[Note, str]] = [];
    for edge_obj in [edge note ->:NoteLink:->] {
        targets = [edge_obj -->][?:Note];
        if targets {
            result.append((targets[0], edge_obj.description));
        }
    }
    return result;
}
