"""Notes and the links between them. Each function works on the signed-in user's own notes."""

node Note {
    has title: str;
    has body: str;
}

edge Link: Note --> Note {}

obj NoteSummary {
    has id: str;
    has title: str;
}

obj NoteView {
    has id: str;
    has title: str;
    has body: str;
    has links_out: list[NoteSummary];
    has backlinks: list[NoteSummary];
}

def _summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) { n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in ordered];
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
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries([root --> ][?:Note]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _find_note(note_id);
    if n is None {
        return None;
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_summaries([n ->:Link:->]),
        backlinks=_summaries([n <-:Link:<-])
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _find_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [a ->:Link:-> b] {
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
    edges = [edge a ->:Link:-> b];
    if not edges {
        return False;
    }
    del edges;
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: dict[str, int] = {jid(start): 0};
    frontier: list[Note] = [start];
    titles: list[str] = [];
    d = 0;
    while d < depth and frontier {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:Link:->] {
                nid = jid(nb);
                if nid not in seen {
                    seen[nid] = d + 1;
                    next_frontier.append(nb);
                    titles.append(nb.title);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
