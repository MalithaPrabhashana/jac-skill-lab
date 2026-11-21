"""Notes and the links between them, per user."""

node Note {
    has title: str;
    has body: str;
}

edge LinksTo: Note --> Note {}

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

def _lower_key(t: str) -> str {
    return t.lower();
}

def _summary_key(s: NoteSummary) -> str {
    return s.title.lower();
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def summaries(notes: list[Note]) -> list[NoteSummary] {
    made = [NoteSummary(id=jid(n), title=n.title) for n in notes];
    return sorted(made, key=_summary_key);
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
    return summaries([root -->][?:Note]);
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
        links_out=summaries([n ->:LinksTo:->]),
        backlinks=summaries([n <-:LinksTo:<-]),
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
    if [edge a ->:LinksTo:-> b] {
        return False;
    }
    a +>:LinksTo:+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = find_note(from_id);
    b = find_note(to_id);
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
    start = find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: list[Note] = [start];
    frontier: list[Note] = [start];
    steps = 0;
    while steps < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                if nb not in seen {
                    seen.append(nb);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        steps += 1;
    }
    titles = [n.title for n in seen if jid(n) != jid(start)];
    return sorted(titles, key=_lower_key);
}
