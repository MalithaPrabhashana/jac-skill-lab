"""Linked notes - per-user notes graph and the links between them."""

node Note {
    has title: str = "",
        body: str = "";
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

def _by_title_ci(s: NoteSummary) -> str {
    return s.title.lower();
}

def _find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def _to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean_title = title.strip();
    clean_body = body.strip();
    if clean_title == "" {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == clean_title.lower() {
            return None;
        }
    }
    note = root ++> Note(title=clean_title, body=clean_body);
    return _to_summary(note);
}

def:protect list_notes -> list[NoteSummary] {
    notes = [n for n in [root -->][?:Note]];
    return sorted([_to_summary(n) for n in notes], key=_by_title_ci);
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    links_out = sorted(
        [_to_summary(n) for n in [note ->:LinksTo:->]],
        key=_by_title_ci
    );
    backlinks = sorted(
        [_to_summary(n) for n in [note <-:LinksTo:<-]],
        key=_by_title_ci
    );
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
    if len([edge from_note ->:LinksTo:-> to_note]) > 0 {
        return False;
    }
    from_note +>:LinksTo:+> to_note;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_note = _find_note(from_id);
    to_note = _find_note(to_id);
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
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: set[str] = {jid(start)};
    titles: list[str] = [];
    frontier: list[Note] = [start];
    hops = 0;
    while hops < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid not in seen {
                    seen.add(nid);
                    titles.append(nb.title);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        hops += 1;
    }
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
