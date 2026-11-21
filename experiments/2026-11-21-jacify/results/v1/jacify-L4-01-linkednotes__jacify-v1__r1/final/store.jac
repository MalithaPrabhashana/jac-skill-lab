"""Notes and the links between them, per user."""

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

def _notes -> list[Note] {
    return [root -->][?:Note];
}

def _note(note_id: str) -> Note | None {
    for n in _notes() {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def _summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) -> str { return n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in ordered];
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    for n in _notes() {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries(_notes());
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _note(note_id);
    if n is None {
        return None;
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_summaries([n ->:LinksTo:->]),
        backlinks=_summaries([n <-:LinksTo:<-])
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _note(from_id);
    b = _note(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [a ->:LinksTo:-> b] {
        return False;
    }
    a +>:LinksTo():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = _note(from_id);
    b = _note(to_id);
    if a is None or b is None {
        return False;
    }
    existed = len([a ->:LinksTo:-> b]) > 0;
    del [edge a ->:LinksTo:-> b];
    return existed;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    # Titles of notes reachable by following links forwards, at most `depth` links away.
    start = _note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {jid(start): 0};
    queue: list[Note] = [start];
    while queue {
        cur = queue.pop(0);
        cur_id = jid(cur);
        if dist[cur_id] >= depth {
            continue;
        }
        for nxt in [cur ->:LinksTo:->] {
            nxt_id = jid(nxt);
            if nxt_id not in dist {
                dist[nxt_id] = dist[cur_id] + 1;
                queue.append(nxt);
            }
        }
    }
    titles: list[str] = [];
    for n in _notes() {
        if jid(n) in dist and jid(n) != jid(start) {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
