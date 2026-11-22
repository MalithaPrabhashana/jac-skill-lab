import from .models { Note, LinkedTo, RelatedNotes }

def:protect create_note(title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    import os;
    ts: int = int(os.times()[4]);
    return root ++> Note(title=title.strip(), text=text.strip(), created=ts);
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect update_note(note_id: str, title: str, text: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            if title.strip() { n.title = title.strip(); }
            if text.strip() { n.text = text.strip(); }
            return True;
        }
    }
    return False;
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

def:protect link_notes(from_id: str, to_id: str) -> bool {
    from_note: Note | None = None;
    to_note: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == from_id { from_note = n; }
        if jid(n) == to_id { to_note = n; }
    }
    if from_note is None or to_note is None { return False; }
    from_note +>:LinkedTo:+> to_note;
    return True;
}

def:protect get_related_notes(note_id: str) -> list[Note] {
    target: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            target = n;
            break;
        }
    }
    if target is None { return []; }
    w = RelatedNotes();
    target spawn w;
    return [n for n in w.related if jid(n) != note_id];
}
