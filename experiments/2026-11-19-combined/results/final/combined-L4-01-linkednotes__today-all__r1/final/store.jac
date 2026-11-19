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

def _own_notes() -> list[Note] {
    return [root -->][?:Note];
}

def _find_note(note_id: str) -> Note | None {
    for n in _own_notes() {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def _by_title(summaries: list[NoteSummary]) -> list[NoteSummary] {
    summaries.sort(key=lambda (s: NoteSummary) { s.title.lower(); });
    return summaries;
}

def _to_summaries(notes: list[Note]) -> list[NoteSummary] {
    items = [NoteSummary(id=jid(n), title=n.title) for n in notes];
    return _by_title(items);
}

def _to_view(note: Note) -> NoteView {
    links_out = _to_summaries([note ->:LinksTo:->]);
    backlinks = _to_summaries([note <-:LinksTo:<-]);
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=links_out,
        backlinks=backlinks
    );
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    trimmed_title = title.strip();
    trimmed_body = body.strip();
    if trimmed_title == "" {
        return None;
    }
    for n in _own_notes() {
        if n.title.lower() == trimmed_title.lower() {
            return None;
        }
    }
    note = root ++> Note(title=trimmed_title, body=trimmed_body);
    return NoteSummary(id=jid(note), title=note.title);
}

def:protect list_notes() -> list[NoteSummary] {
    return _to_summaries(_own_notes());
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    return _to_view(note);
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
    existing_ids = [jid(n) for n in [from_note ->:LinksTo:->]];
    if to_id in existing_ids {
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
    existing_ids = [jid(n) for n in [from_note ->:LinksTo:->]];
    if to_id not in existing_ids {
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
    visited: dict[str, bool] = {jid(start): True};
    frontier = [start];
    titles: list[str] = [];
    current_depth = 0;
    while current_depth < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for neighbor in [n ->:LinksTo:->] {
                nid = jid(neighbor);
                if nid not in visited {
                    visited[nid] = True;
                    titles.append(neighbor.title);
                    next_frontier.append(neighbor);
                }
            }
        }
        frontier = next_frontier;
        current_depth += 1;
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
