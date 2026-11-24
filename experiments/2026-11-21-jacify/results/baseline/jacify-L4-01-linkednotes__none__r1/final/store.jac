"""Notes and the links between them, per user. Each signed-in user gets their
own isolated `root`, so a note lives as a `Note` node hanging off the
caller's root and is never reachable from anyone else's root."""

node Note {
    has title: str,
        body: str = "";
}

edge LinksTo: Note --> Note {}

obj:pub NoteSummary {
    has id: str,
        title: str;
}

obj:pub NoteView {
    has id: str,
        title: str,
        body: str,
        links_out: list[NoteSummary],
        backlinks: list[NoteSummary];
}

def _notes -> list[Note] {
    return [root --> [?:Note]];
}

def _summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) { n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in ordered];
}

def _find_note(note_id: str) -> Note | None {
    for n in _notes() {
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
    for n in _notes() {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    n = Note(title=clean, body=body.strip());
    root ++> n;
    return NoteSummary(id=jid(n), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries(_notes());
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _find_note(note_id);
    if n is None {
        return None;
    }
    out = [t for t in [n ->:LinksTo:->]];
    back = [t for t in [n <-:LinksTo:<-]];
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_summaries(out),
        backlinks=_summaries(back)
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
    for t in [a ->:LinksTo:->] {
        if jid(t) == jid(b) {
            return False;
        }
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
    return a del ->:LinksTo:-> b;
}

"""Titles of notes reachable by following links forwards, at most `depth` links away."""
def:protect related(note_id: str, depth: int = 2) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {jid(start): 0};
    found: list[Note] = [];
    queue: list[Note] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        cur_depth = dist[jid(cur)];
        if cur_depth >= depth {
            continue;
        }
        for nxt in [cur ->:LinksTo:->] {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = cur_depth + 1;
                found.append(nxt);
                queue.append(nxt);
            }
        }
    }
    return sorted([n.title for n in found], key=lambda (t: str) { t.lower(); });
}
