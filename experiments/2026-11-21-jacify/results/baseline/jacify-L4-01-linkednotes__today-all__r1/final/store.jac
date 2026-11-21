"""Notes and the links between them, per user."""

node Note {
    has title: str = "",
        body: str = "";
}

edge LinksTo: Note --> Note {}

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
    for n in [root --> ][?:Note] {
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
    for n in [root --> ][?:Note] {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    note = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(note), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    notes = [root --> ][?:Note];
    notes.sort(key=lambda (n: Note) { n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    out = [note ->:LinksTo:->];
    back = [note <-:LinksTo:<-];
    out.sort(key=lambda (n: Note) { n.title.lower(); });
    back.sort(key=lambda (n: Note) { n.title.lower(); });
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
    del note;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [edge a ->:LinksTo:-> b] {
        return False;
    }
    a +>:LinksTo():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    if not [edge a ->:LinksTo:-> b] {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {jid(start): 0};
    found: dict[str, Note] = {};
    queue: list[Note] = [start];
    while queue {
        cur = queue.pop(0);
        cur_dist = dist[jid(cur)];
        if cur_dist >= depth {
            continue;
        }
        for nxt in [cur ->:LinksTo:->] {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = cur_dist + 1;
                found[nid] = nxt;
                queue.append(nxt);
            }
        }
    }
    titles = [n.title for n in found.values()];
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
