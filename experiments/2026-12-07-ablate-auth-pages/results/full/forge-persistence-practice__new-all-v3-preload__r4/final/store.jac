node Note {
    has title: str,
        text: str,
        favorite: bool = False;
}

def:protect add_note(title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    return root ++> Note(title=title.strip(), text=text.strip());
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
    note: Note | None = None;
    note = get_note(note_id);
    if note is None {
        return False;
    }
    note.title = title.strip();
    note.text = text.strip();
    return True;
}

def:protect toggle_favorite(note_id: str) -> bool {
    note: Note | None = None;
    note = get_note(note_id);
    if note is None {
        return False;
    }
    note.favorite = not note.favorite;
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
