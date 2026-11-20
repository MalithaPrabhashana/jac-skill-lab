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

def _find_note(note_id: str) -> Note | None {
    for n in [root-->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    trimmed_title = title.strip();
    trimmed_body = body.strip();
    if trimmed_title == "" {
        return None;
    }
    for n in [root-->][?:Note] {
        if n.title.lower() == trimmed_title.lower() {
            return None;
        }
    }
    note = root ++> Note(title=trimmed_title, body=trimmed_body);
    return NoteSummary(id=jid(note), title=note.title);
}

def:protect list_notes() -> list[NoteSummary] {
    notes = sorted([root-->][?:Note], key=lambda (n: Note) { n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    out_links = sorted(
        [note ->:LinksTo:->][?:Note],
        key=lambda (n: Note) { n.title.lower(); }
    );
    in_links = sorted(
        [note <-:LinksTo:<-][?:Note],
        key=lambda (n: Note) { n.title.lower(); }
    );
    links_out = [NoteSummary(id=jid(n), title=n.title) for n in out_links];
    backlinks = [NoteSummary(id=jid(n), title=n.title) for n in in_links];
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=links_out,
        backlinks=backlinks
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
    if from_id == to_id {
        return False;
    }
    from_note = _find_note(from_id);
    to_note = _find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    if [edge from_note ->:LinksTo:-> to_note] {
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
    if not [edge from_note ->:LinksTo:-> to_note] {
        return False;
    }
    del [edge from_note ->:LinksTo:-> to_note];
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
    seen_ids: list[str] = [jid(start)];
    titles: list[str] = [];
    frontier: list[Note] = [start];
    d = 0;
    while d < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for m in [n ->:LinksTo:->] {
                mid = jid(m);
                if mid not in seen_ids {
                    seen_ids.append(mid);
                    titles.append(m.title);
                    next_frontier.append(m);
                }
            }
        }
        frontier = next_frontier;
        d = d + 1;
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
