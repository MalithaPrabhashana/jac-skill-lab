"""Notes and the links between them, per user.

Each signed-in user gets their own isolated `root` node (the framework binds it
from the caller's bearer token). Notes are `Note` nodes hanging off `root`;
links between notes are `LinksTo` edges between `Note` nodes. Isolation falls
out of always walking from `root` rather than from any global store.
"""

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
        links_out: list[NoteSummary] = [],
        backlinks: list[NoteSummary] = [];
}

def:protect _owned_notes -> list[Note] {
    return [root -->[?:Note]];
}

def:protect _find_note(note_id: str) -> Note | None {
    for n in _owned_notes() {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:priv _summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def:priv _title_of(n: Note) -> str {
    return n.title.lower();
}

def:priv _summaries(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=_title_of);
    return [_summary(n) for n in ordered];
}

def:protect add_note(title: str, body: str = "") -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    for n in _owned_notes() {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    note = root ++> Note(title=clean, body=body.strip());
    return _summary(note);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries(_owned_notes());
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    out = [note ->:LinksTo:->];
    back = [note <-:LinksTo:<-];
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=_summaries(out),
        backlinks=_summaries(back)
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
    return a del ->:LinksTo:-> b;
}

"""Titles of notes reachable by following links forwards, at most `depth` links away."""
def:protect related(note_id: str, depth: int = 2) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    start_id = jid(start);
    dist: dict[str, int] = {start_id: 0};
    titles: dict[str, str] = {start_id: start.title};
    queue: list[Note] = [start];
    while queue {
        cur = queue.pop(0);
        cur_id = jid(cur);
        if dist[cur_id] >= depth {
            continue;
        }
        for nxt in [cur ->:LinksTo:->] {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = dist[cur_id] + 1;
                titles[nid] = nxt.title;
                queue.append(nxt);
            }
        }
    }
    result = [titles[i] for i in dist if i != start_id];
    return sorted(result, key=str.lower);
}
