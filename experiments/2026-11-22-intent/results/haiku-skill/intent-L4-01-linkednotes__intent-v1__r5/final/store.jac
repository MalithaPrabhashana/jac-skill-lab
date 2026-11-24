node Note {
    has title: str,
        content: str,
        created_at: float;
}

edge Link: Note --> Note {}

def:protect create_note(title: str, content: str) -> Note | None {
    if not title.strip() or not content.strip() { return None; }
    n = Note(title=title.strip(), content=content.strip(), created_at=0.0);
    root ++> n;
    return n;
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def:protect list_notes -> list[Note] {
    notes: list[Note] = [root -->][?:Note];
    return sorted(notes, key=lambda (n: Note) { return -n.created_at; });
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
    from_n: Note | None = None;
    to_n: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == from_id { from_n = n; }
        if jid(n) == to_id { to_n = n; }
    }
    if from_n is None or to_n is None { return False; }
    from_n +>:Link:+> to_n;
    return True;
}

def:protect unlink_notes(from_id: str, to_id: str) -> bool {
    from_n: Note | None = None;
    to_n: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == from_id { from_n = n; }
        if jid(n) == to_id { to_n = n; }
    }
    if from_n is None or to_n is None { return False; }
    del [edge from_n ->:Link:-> to_n];
    return True;
}

walker GetRelatedNotes {
    has related: list[Note] = [],
        seen: set[str] = set();

    can step with Note entry {
        node_id: str = jid(here);
        if node_id in self.seen { skip; }
        self.seen.add(node_id);
        self.related.append(here);
        visit [here ->:Link:->];
        visit [here <-:Link:<-];
    }
}

def:protect get_related_notes(note_id: str) -> list[Note] {
    note: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id { note = n; break; }
    }
    if note is None { return []; }

    w = GetRelatedNotes();
    note spawn w;
    related: list[Note] = [n for n in w.related if jid(n) != note_id];
    return related;
}
