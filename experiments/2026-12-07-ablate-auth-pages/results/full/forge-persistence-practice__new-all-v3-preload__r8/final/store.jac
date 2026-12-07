node Note {
    has title: str,
        text: str,
        favorite: bool = False,
        created: int = 0;
}

def:protect add_note(title: str, text: str) -> Note | None {
    if not title.strip() or not text.strip() { return None; }
    import datetime;
    created = int(datetime.datetime.now().timestamp());
    return root ++> Note(title=title.strip(), text=text.strip(), created=created);
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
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

def:protect delete_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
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

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}
