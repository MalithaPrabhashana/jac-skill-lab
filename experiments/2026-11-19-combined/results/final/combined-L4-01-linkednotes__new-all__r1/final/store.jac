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

def _find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    t = title.strip();
    b = body.strip();
    if not t {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == t.lower() {
            return None;
        }
    }
    made = root ++> Note(title=t, body=b);
    return NoteSummary(id=jid(made), title=made.title);
}

def:protect list_notes() -> list[NoteSummary] {
    notes = sorted([root -->][?:Note], key=lambda (n: Note) -> str { return n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _find_note(note_id);
    if n is None {
        return None;
    }
    outs = sorted([n ->:LinksTo:->], key=lambda (x: Note) -> str { return x.title.lower(); });
    ins = sorted([n <-:LinksTo:<-], key=lambda (x: Note) -> str { return x.title.lower(); });
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=[NoteSummary(id=jid(x), title=x.title) for x in outs],
        backlinks=[NoteSummary(id=jid(x), title=x.title) for x in ins]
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
    if from_id == to_id {
        return False;
    }
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    existing = [edge a ->:LinksTo:-> b];
    if len(existing) > 0 {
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
    if len(existing) == 0 {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    if depth < 1 {
        return [];
    }
    start = _find_note(note_id);
    if start is None {
        return [];
    }
    seen: list[Note] = [start];
    frontier: list[Note] = [start];
    result: list[Note] = [];
    d = 0;
    while d < depth {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                if nb not in seen {
                    seen.append(nb);
                    next_frontier.append(nb);
                    result.append(nb);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
        if len(frontier) == 0 {
            break;
        }
    }
    titles = [n.title for n in result];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
