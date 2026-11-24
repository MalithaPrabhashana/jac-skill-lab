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

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean_title = title.strip();
    clean_body = body.strip();
    if not clean_title {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == clean_title.lower() {
            return None;
        }
    }
    made = root ++> Note(title=clean_title, body=clean_body);
    return to_summary(made);
}

def:protect list_notes() -> list[NoteSummary] {
    notes = [to_summary(n) for n in [root -->][?:Note]];
    return sorted(notes, key=by_title_lower);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    links_out = sorted([to_summary(t) for t in [n ->:LinksTo:->]], key=by_title_lower);
    backlinks = sorted([to_summary(f) for f in [n <-:LinksTo:<-]], key=by_title_lower);
    return NoteView(id=jid(n), title=n.title, body=n.body, links_out=links_out, backlinks=backlinks);
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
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
    f = find_note(from_id);
    t = find_note(to_id);
    if f is None or t is None {
        return False;
    }
    existing = [x for x in [f ->:LinksTo:->] if jid(x) == to_id];
    if existing {
        return False;
    }
    f +>:LinksTo():+> t;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    f = find_note(from_id);
    t = find_note(to_id);
    if f is None or t is None {
        return False;
    }
    existing = [x for x in [f ->:LinksTo:->] if jid(x) == to_id];
    if not existing {
        return False;
    }
    del [edge f ->:LinksTo:-> t];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: dict[str, int] = {};
    frontier = [start];
    d = 0;
    while frontier and d < depth {
        d += 1;
        next_frontier = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid == note_id {
                    continue;
                }
                if nid in seen {
                    continue;
                }
                seen[nid] = d;
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    titles = [n.title for n in [root -->][?:Note] if jid(n) in seen];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
