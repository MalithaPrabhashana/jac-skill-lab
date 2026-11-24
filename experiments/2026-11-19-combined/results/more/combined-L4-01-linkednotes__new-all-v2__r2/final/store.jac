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

def:priv note_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def:priv sort_summaries(items: list[NoteSummary]) -> list[NoteSummary] {
    return sorted(items, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
}

def:priv find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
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
    return note_summary(made);
}

def:protect list_notes -> list[NoteSummary] {
    return sort_summaries([note_summary(n) for n in [root -->][?:Note]]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    outs = sort_summaries([note_summary(t) for t in [n ->:LinksTo:->]]);
    ins = sort_summaries([note_summary(f) for f in [n <-:LinksTo:<-]]);
    return NoteView(id=jid(n), title=n.title, body=n.body, links_out=outs, backlinks=ins);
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
    from_note = find_note(from_id);
    to_note = find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    if to_note in [from_note ->:LinksTo:->] {
        return False;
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
    existing = [edge from_note ->:LinksTo:-> to_note];
    if not existing {
        return False;
    }
    del [edge from_note ->:LinksTo:-> to_note];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: dict[str, int] = {};
    frontier: list[Note] = [start];
    seen[jid(start)] = 0;
    titles: dict[str, str] = {};
    d = 0;
    while d < depth and frontier {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                nid = jid(nxt);
                if nid not in seen {
                    seen[nid] = d + 1;
                    titles[nid] = nxt.title;
                    next_frontier.append(nxt);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    return sorted(titles.values(), key=lambda (t: str) -> str { return t.lower(); });
}
