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
    has links_out: list[NoteSummary] = [];
    has backlinks: list[NoteSummary] = [];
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
    if t == "" {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == t.lower() {
            return None;
        }
    }
    note = root ++> Note(title=t, body=b);
    return NoteSummary(id=jid(note), title=note.title);
}

def:protect list_notes() -> list[NoteSummary] {
    summaries = [NoteSummary(id=jid(n), title=n.title) for n in [root -->][?:Note]];
    summaries.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
    return summaries;
}

def:protect get_note(note_id: str) -> NoteView | None {
    target = find_note(note_id);
    if target is None {
        return None;
    }
    links_out = [NoteSummary(id=jid(n), title=n.title) for n in [target ->:LinksTo:->]];
    backlinks = [NoteSummary(id=jid(n), title=n.title) for n in [target <-:LinksTo:<-]];
    links_out.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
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
    target = find_note(note_id);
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
    from_note = find_note(from_id);
    to_note = find_note(to_id);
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
    from_note = find_note(from_id);
    to_note = find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    if len([edge from_note ->:LinksTo:-> to_note]) == 0 {
        return False;
    }
    del [edge from_note ->:LinksTo:-> to_note];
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
    visited: dict[str, bool] = {};
    visited[jid(start)] = True;
    frontier: list[Note] = [start];
    titles: list[str] = [];
    d = 0;
    while d < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                nid = jid(nxt);
                if nid not in visited {
                    visited[nid] = True;
                    titles.append(nxt.title);
                    next_frontier.append(nxt);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
