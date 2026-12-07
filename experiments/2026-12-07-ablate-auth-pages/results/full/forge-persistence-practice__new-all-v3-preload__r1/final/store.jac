node Note {
    has title: str,
        text: str,
        is_favorite: bool = False;
}

def:protect add_note(title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    return root ++> Note(title=title.strip(), text=text.strip());
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect edit_note(note_id: str, title: str, text: str) -> bool {
    note: Note | None = None;
    note = get_note(note_id);
    if note is None { return False; }
    if title.strip() { note.title = title.strip(); }
    if text.strip() { note.text = text.strip(); }
    return True;
}

def:protect toggle_favorite(note_id: str) -> bool {
    note: Note | None = None;
    note = get_note(note_id);
    if note is None { return False; }
    note.is_favorite = not note.is_favorite;
    return True;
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

walker:protect ListNotes {
    has reports: list[Note] = [];
    can start with Root entry { visit [-->][?:Note]; }
    can each with Note entry { report here; }
}
