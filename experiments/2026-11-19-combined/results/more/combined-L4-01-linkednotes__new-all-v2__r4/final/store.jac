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

def _title_key(s: str) -> str {
    return s.lower();
}

def _summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def _by_title(notes: list[Note]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: Note) -> str { return n.title.lower(); });
    return [_summary(n) for n in ordered];
}

def _find(note_id: str) -> Note | None {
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
    return _summary(made);
}

def:protect list_notes -> list[NoteSummary] {
    return _by_title([root -->][?:Note]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _find(note_id);
    if n is None {
        return None;
    }
    outs = [n ->:LinksTo:->];
    ins = [n <-:LinksTo:<-];
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_by_title(outs),
        backlinks=_by_title(ins)
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _find(note_id);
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
    f = _find(from_id);
    t = _find(to_id);
    if f is None or t is None {
        return False;
    }
    if len([edge f ->:LinksTo:-> t]) > 0 {
        return False;
    }
    f +>:LinksTo():+> t;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    f = _find(from_id);
    t = _find(to_id);
    if f is None or t is None {
        return False;
    }
    if len([edge f ->:LinksTo:-> t]) == 0 {
        return False;
    }
    del [edge f ->:LinksTo:-> t];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = _find(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: dict[str, bool] = {};
    seen[jid(start)] = True;
    frontier: list[Note] = [start];
    result: list[str] = [];
    cur_depth = 0;
    while cur_depth < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid not in seen {
                    seen[nid] = True;
                    result.append(nb.title);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        cur_depth += 1;
    }
    return sorted(result, key=_title_key);
}
