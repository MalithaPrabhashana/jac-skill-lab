"""Notes and the links between them, scoped to the logged-in user's own graph."""

node Note {
    has title: str,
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

def:priv _summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def:priv _sorted_summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) -> str { return n.title.lower(); });
    return [_summary(n) for n in ordered];
}

def:priv _find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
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
    return _summary(made);
}

def:protect list_notes -> list[NoteSummary] {
    return _sorted_summaries([root -->][?:Note]);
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
        links_out=_sorted_summaries([n ->:LinksTo:->]),
        backlinks=_sorted_summaries([n <-:LinksTo:<-])
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _find_note(note_id);
    if n is None {
        return False;
    }
    del [edge n ->:LinksTo:->];
    del [edge n <-:LinksTo:<-];
    del n;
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
    existing = [edge a ->:LinksTo:-> b];
    if not existing {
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
    queue: list[Note] = [start];
    found: list[Note] = [];
    idx = 0;
    while idx < len(queue) {
        cur = queue[idx];
        idx += 1;
        cur_dist = dist[jid(cur)];
        if cur_dist >= depth {
            continue;
        }
        for nxt in [cur ->:LinksTo:->] {
            if jid(nxt) not in dist {
                dist[jid(nxt)] = cur_dist + 1;
                queue.append(nxt);
                found.append(nxt);
            }
        }
    }
    titles = [n.title for n in found];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
