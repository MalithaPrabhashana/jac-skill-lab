"""Per-user notes and the links between them."""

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

def by_title_lower(s: NoteSummary) -> str {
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

def:protect list_notes -> list[NoteSummary] {
    notes = [NoteSummary(id=jid(n), title=n.title) for n in [root -->][?:Note]];
    return sorted(notes, key=by_title_lower);
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = find_note(note_id);
    if note is None {
        return None;
    }
    outs = sorted(
        [NoteSummary(id=jid(o), title=o.title) for o in [note ->:LinksTo:->]],
        key=by_title_lower
    );
    ins = sorted(
        [NoteSummary(id=jid(i), title=i.title) for i in [note <-:LinksTo:<-]],
        key=by_title_lower
    );
    return NoteView(id=jid(note), title=note.title, body=note.body, links_out=outs, backlinks=ins);
}

def:protect delete_note(note_id: str) -> bool {
    note = find_note(note_id);
    if note is None {
        return False;
    }
    del [edge note ->:LinksTo:->];
    del [edge note <-:LinksTo:<-];
    del note;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    if from_id == to_id {
        return False;
    }
    from_note = find_note(from_id);
    to_note = find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    for existing in [from_note ->:LinksTo:->] {
        if jid(existing) == to_id {
            return False;
        }
    }
    from_note +>:LinksTo():+> to_note;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_note = find_note(from_id);
    to_note = find_note(to_id);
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
    start = find_note(note_id);
    if start is None {
        return [];
    }
    found: dict[str, Note] = {};
    frontier: list[Note] = [start];
    d = 0;
    while d < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid != jid(start) and nid not in found {
                    found[nid] = nb;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    titles = [found[k].title for k in found];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
