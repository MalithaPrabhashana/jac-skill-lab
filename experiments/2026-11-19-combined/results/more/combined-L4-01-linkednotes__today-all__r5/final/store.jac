"""Linked notes - per-user notes and the links between them."""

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

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def out_neighbors(n: Note) -> list[Note] {
    return [n -->][?:Note];
}

def find_my_note(note_id: str) -> Note | None {
    found: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            found = n;
        }
    }
    return found;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    trimmed_title = title.strip();
    trimmed_body = body.strip();
    if trimmed_title == "" {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == trimmed_title.lower() {
            return None;
        }
    }
    note = root ++> Note(title=trimmed_title, body=trimmed_body);
    return to_summary(note);
}

def:protect list_notes -> list[NoteSummary] {
    notes = [to_summary(n) for n in [root -->][?:Note]];
    notes.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
    return notes;
}

def:protect get_note(note_id: str) -> NoteView | None {
    target = find_my_note(note_id);
    if target is None {
        return None;
    }
    links_out = [to_summary(n) for n in [target ->:LinksTo:->]];
    links_out.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
    backlinks = [to_summary(n) for n in [target <-:LinksTo:<-]];
    backlinks.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
    return NoteView(
        id=jid(target),
        title=target.title,
        body=target.body,
        links_out=links_out,
        backlinks=backlinks
    );
}

def:protect delete_note(note_id: str) -> bool {
    target = find_my_note(note_id);
    if target is None {
        return False;
    }
    del target;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    if from_id == to_id {
        return False;
    }
    from_note = find_my_note(from_id);
    to_note = find_my_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    existing = [edge from_note ->:LinksTo:-> to_note];
    if len(existing) > 0 {
        return False;
    }
    from_note +>:LinksTo():+> to_note;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_note = find_my_note(from_id);
    to_note = find_my_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    existing = [edge from_note ->:LinksTo:-> to_note];
    if len(existing) == 0 {
        return False;
    }
    del [edge from_note ->:LinksTo:-> to_note];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    if depth < 1 {
        return [];
    }
    start = find_my_note(note_id);
    if start is None {
        return [];
    }
    visited: dict[str, bool] = {};
    visited[jid(start)] = True;
    frontier: list[Note] = [start];
    titles: list[str] = [];
    hops = 0;
    while hops < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for current in frontier {
            for neighbor in out_neighbors(current) {
                nid = jid(neighbor);
                if nid not in visited {
                    visited[nid] = True;
                    titles.append(neighbor.title);
                    next_frontier.append(neighbor);
                }
            }
        }
        frontier = next_frontier;
        hops += 1;
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
