"""Notes and the links between them, per user."""

node Note {
    has title: str,
        body: str = "";
}

edge Link: Note --> Note {}

obj NoteSummary {
    has id: str,
        title: str;
}

obj NoteView {
    has id: str,
        title: str,
        body: str,
        links_out: list[NoteSummary],
        backlinks: list[NoteSummary];
}

def _find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def _by_title(notes: list[Note]) -> list[Note] {
    return sorted(notes, key=lambda (n: Note) -> str { return n.title.lower(); });
}

def:protect add_note(title: str, body: str = "") -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    notes = _by_title([root -->][?:Note]);
    return [NoteSummary(id=jid(n), title=n.title) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    out = _by_title([note ->:Link:->]);
    back = _by_title([note <-:Link:<-]);
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=[NoteSummary(id=jid(n), title=n.title) for n in out],
        backlinks=[NoteSummary(id=jid(n), title=n.title) for n in back],
    );
}

def:protect delete_note(note_id: str) -> bool {
    note = _find_note(note_id);
    if note is None {
        return False;
    }
    del [edge note ->:Link:->];
    del [edge note <-:Link:<-];
    del note;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if len([edge a ->:Link:-> b]) > 0 {
        return False;
    }
    a +>:Link():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    existing = [edge a ->:Link:-> b];
    if len(existing) == 0 {
        return False;
    }
    del [edge a ->:Link:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    start_id = jid(start);
    dist: dict[str, int] = {start_id: 0};
    queue: list[Note] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        cur_dist = dist[jid(cur)];
        if cur_dist >= depth {
            continue;
        }
        for nxt in [cur ->:Link:->] {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = cur_dist + 1;
                queue.append(nxt);
            }
        }
    }
    ids = [i for i in dist if i != start_id];
    if len(ids) == 0 {
        return [];
    }
    titles = [n.title for n in [root -->][?:Note] if jid(n) in ids];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
