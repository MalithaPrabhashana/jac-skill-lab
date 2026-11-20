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
    note = root ++> Note(title=t, body=b);
    return NoteSummary(id=jid(note), title=note.title);
}

def:protect list_notes -> list[NoteSummary] {
    views = [NoteSummary(id=jid(n), title=n.title) for n in [root -->][?:Note]];
    views.sort(key=lambda (v: NoteSummary) { v.title.lower(); });
    return views;
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    outs = [NoteSummary(id=jid(n), title=n.title) for n in [note ->:LinksTo:->]];
    outs.sort(key=lambda (v: NoteSummary) { v.title.lower(); });
    ins = [NoteSummary(id=jid(n), title=n.title) for n in [note <-:LinksTo:<-]];
    ins.sort(key=lambda (v: NoteSummary) { v.title.lower(); });
    return NoteView(id=jid(note), title=note.title, body=note.body, links_out=outs, backlinks=ins);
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
    existing = [edge from_note ->:LinksTo:-> to_note];
    if len(existing) > 0 {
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
    start = _find_note(note_id);
    if start is None {
        return [];
    }
    visited: dict[str, bool] = {};
    visited[jid(start)] = True;
    frontier: list[Note] = [start];
    found: list[Note] = [];
    cur_depth = 0;
    while cur_depth < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid not in visited {
                    visited[nid] = True;
                    found.append(nb);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        cur_depth += 1;
    }
    titles = [n.title for n in found];
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
