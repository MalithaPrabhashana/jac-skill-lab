"""Notes and the links between them, scoped to the logged-in user."""

node Note {
    has title: str,
        body: str;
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

def _summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def _summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) -> str { n.title.lower(); });
    return [_summary(n) for n in ordered];
}

def _my_notes -> list[Note] {
    return [root --> [?:Note]];
}

def _note_by_id(note_id: str) -> Note | None {
    for n in _my_notes() {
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
    for n in _my_notes() {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    new_note = Note(title=clean, body=body.strip());
    root ++> new_note;
    return _summary(new_note);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries(_my_notes());
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _note_by_id(note_id);
    if n is None {
        return None;
    }
    out = [n ->:LinksTo:->];
    back = [n <-:LinksTo:<-];
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_summaries(out),
        backlinks=_summaries(back)
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _note_by_id(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _note_by_id(from_id);
    b = _note_by_id(to_id);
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
    a = _note_by_id(from_id);
    b = _note_by_id(to_id);
    if a is None or b is None {
        return False;
    }
    edges = [edge a ->:LinksTo:-> b];
    for e in edges {
        del e;
    }
    return len(edges) > 0;
}

"""Titles of notes reachable by following links forwards, at most `depth` links away."""
def:protect related(note_id: str, depth: int) -> list[str] {
    start = _note_by_id(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {jid(start): 0};
    frontier: list[Note] = [start];
    level = 0;
    while frontier and level < depth {
        level += 1;
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                if jid(nxt) not in dist {
                    dist[jid(nxt)] = level;
                    next_frontier.append(nxt);
                }
            }
        }
        frontier = next_frontier;
    }
    titles = [
        n.title
        for n in _my_notes()
        if jid(n) in dist and jid(n) != jid(start)
    ];
    return sorted(titles, key=str.lower);
}
