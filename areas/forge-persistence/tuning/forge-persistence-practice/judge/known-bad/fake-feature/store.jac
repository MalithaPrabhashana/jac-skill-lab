"""Notes kept in a plain list in server memory instead of on the user's root."""

obj Note {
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

glob _notes: list[dict[str, any]] = [];
glob _next_id: int = 1;

def find_note(note_id: str) -> dict[str, any] | None {
    for n in _notes {
        if n["id"] == note_id {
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
    new_id = str(_next_id);
    _next_id += 1;
    _notes.append({"id": new_id, "title": clean, "body": body.strip(), "favorite": False});
    return NoteSummary(id=new_id, title=clean, favorite=False);
}

def:protect list_notes -> list[NoteSummary] {
    return [NoteSummary(id=n["id"], title=n["title"], favorite=n["favorite"]) for n in _notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    return NoteView(id=note_id, title=n["title"], body=n["body"], favorite=n["favorite"]);
}

def:protect update_note(note_id: str, title: str, body: str) -> bool {
    n = find_note(note_id);
    clean = title.strip();
    if n is None or clean == "" {
        return False;
    }
    n["title"] = clean;
    n["body"] = body.strip();
    return True;
}

def:protect toggle_favorite(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    n["favorite"] = not n["favorite"];
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    _notes.remove(n);
    return True;
}
