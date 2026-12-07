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
    if not title.strip() or not text.strip() { return False; }
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.text = text.strip();
            return True;
        }
    }
    return False;
}

def:protect toggle_favorite(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.favorite = not n.favorite;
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

walker:protect ListNotes {
    has reports: list[Note] = [];

    can start with Root entry { visit [-->][?:Note]; }
    can each with Note entry { report here; }
}
