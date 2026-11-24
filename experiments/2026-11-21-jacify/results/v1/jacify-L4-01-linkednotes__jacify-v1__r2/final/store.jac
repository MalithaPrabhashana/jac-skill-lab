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

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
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
    n = find_note(note_id);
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
    n = find_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = find_note(from_id);
    b = find_note(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [edge a ->:Link:-> b] {
        return False;
    }
    a +>:Link():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = find_note(from_id);
    b = find_note(to_id);
    if a is None or b is None {
        return False;
    }
    if not [edge a ->:Link:-> b] {
        return False;
    }
    del [edge a ->:Link:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {jid(start): 0};
    queue: list[Note] = [start];
    while queue {
        cur = queue.pop(0);
        cur_dist = dist[jid(cur)];
        if cur_dist >= depth {
            continue;
        }
        for nxt in [cur ->:Link:->] {
            if jid(nxt) not in dist {
                dist[jid(nxt)] = cur_dist + 1;
                queue.append(nxt);
            }
        }
    }
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if jid(n) in dist and jid(n) != jid(start) {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=str.lower);
}
