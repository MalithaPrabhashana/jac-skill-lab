"""Notes on the user's root: title, body, and a favorite flag, all persisted."""

node Note {
    has title: str,
        body: str,
        favorite: bool = False;
}

obj NoteSummary {
    has id: str = "",
        title: str = "",
        favorite: bool = False;
}

obj NoteView {
    has id: str = "",
        title: str = "",
        body: str = "",
        favorite: bool = False;
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean, favorite=False);
}

def:protect list_notes -> list[NoteSummary] {
    return [NoteSummary(id=jid(n), title=n.title, favorite=n.favorite) for n in [root -->][?:Note]];
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    return NoteView(id=note_id, title=n.title, body=n.body, favorite=n.favorite);
}

def:protect update_note(note_id: str, title: str, body: str) -> bool {
    n = find_note(note_id);
    clean = title.strip();
    if n is None or clean == "" {
        return False;
    }
    n.title = clean;
    n.body = body.strip();
    return True;
}

def:protect toggle_favorite(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    n.favorite = not n.favorite;
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}
