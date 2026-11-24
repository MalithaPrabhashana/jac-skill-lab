"""Notes and the links between them, per user."""

node Note {
    has title: str,
        body: str;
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

def _by_title(notes: list[Note]) -> list[Note] {
    return sorted(notes, key=lambda (n: Note) -> str { return n.title.lower(); });
}

def _summaries(notes: list[Note]) -> list[NoteSummary] {
    return [NoteSummary(id=jid(n), title=n.title) for n in _by_title(notes)];
}

def note_by_id(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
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
    for n in [root -->][?:Note] {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries([root -->][?:Note]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = note_by_id(note_id);
    if n is None {
        return None;
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_summaries([n ->:Link:->]),
        backlinks=_summaries([n <-:Link:<-]),
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = note_by_id(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = note_by_id(from_id);
    b = note_by_id(to_id);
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
    a = note_by_id(from_id);
    b = note_by_id(to_id);
    if a is None or b is None {
        return False;
    }
    es = [edge a ->:Link:-> b];
    if len(es) == 0 {
        return False;
    }
    del [edge a ->:Link:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = note_by_id(note_id);
    if start is None or depth < 1 {
        return [];
    }
    start_id = jid(start);
    dist: dict[str, int] = {start_id: 0};
    queue: list[Note] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        cur_id = jid(cur);
        if dist[cur_id] >= depth {
            continue;
        }
        for nxt in [cur ->:Link:->] {
            nxt_id = jid(nxt);
            if nxt_id not in dist {
                dist[nxt_id] = dist[cur_id] + 1;
                queue.append(nxt);
            }
        }
    }
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if jid(n) in dist and jid(n) != start_id {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
