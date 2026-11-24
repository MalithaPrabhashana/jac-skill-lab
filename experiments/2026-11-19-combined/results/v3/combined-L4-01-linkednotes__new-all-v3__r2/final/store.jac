node Note {
    has title: str,
        body: str;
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
    return NoteSummary(id=jid(made), title=t);
}

def:protect list_notes() -> list[NoteSummary] {
    notes = sorted([root -->][?:Note], key=lambda (n: Note) -> str { return n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    target = _find_note(note_id);
    if target is None {
        return None;
    }
    outs = sorted([target ->:LinksTo:->], key=lambda (n: Note) -> str { return n.title.lower(); });
    ins = sorted([target <-:LinksTo:<-], key=lambda (n: Note) -> str { return n.title.lower(); });
    return NoteView(
        id=jid(target),
        title=target.title,
        body=target.body,
        links_out=[NoteSummary(id=jid(n), title=n.title) for n in outs],
        backlinks=[NoteSummary(id=jid(n), title=n.title) for n in ins]
    );
}

def:protect delete_note(note_id: str) -> bool {
    target = _find_note(note_id);
    if target is None {
        return False;
    }
    del [edge target ->:LinksTo:->];
    del [edge target <-:LinksTo:<-];
    del target;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    if from_id == to_id {
        return False;
    }
    from_note = _find_note(from_id);
    to_note = _find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    if len([edge from_note ->:LinksTo:-> to_note]) > 0 {
        return False;
    }
    from_note +>:LinksTo():+> to_note;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_note = _find_note(from_id);
    to_note = _find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    edges = [edge from_note ->:LinksTo:-> to_note];
    if len(edges) == 0 {
        return False;
    }
    del edges;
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
    found: dict[str, Note] = {};
    seen_ids: list[str] = [jid(start)];
    frontier: list[Note] = [start];
    step = 0;
    while step < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nb_id = jid(nb);
                if nb_id not in seen_ids {
                    seen_ids.append(nb_id);
                    found[nb_id] = nb;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        step += 1;
    }
    titles = [n.title for n in found.values()];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
