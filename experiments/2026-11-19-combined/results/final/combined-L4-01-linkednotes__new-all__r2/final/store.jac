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

def:priv _find_note(note_id: str) -> Note | None {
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

def:protect list_notes() -> list[NoteSummary] {
    notes = [NoteSummary(id=jid(n), title=n.title) for n in [root -->][?:Note]];
    return sorted(notes, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    outs = [NoteSummary(id=jid(n), title=n.title) for n in [note ->:LinksTo:->]];
    ins = [NoteSummary(id=jid(n), title=n.title) for n in [note <-:LinksTo:<-]];
    outs = sorted(outs, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
    ins = sorted(ins, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
    return NoteView(id=jid(note), title=note.title, body=note.body, links_out=outs, backlinks=ins);
}

def:protect delete_note(note_id: str) -> bool {
    note = _find_note(note_id);
    if note is None {
        return False;
    }
    for e in [edge note ->:LinksTo:->] {
        del e;
    }
    for e in [edge note <-:LinksTo:<-] {
        del e;
    }
    del note;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    if from_id == to_id {
        return False;
    }
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:LinksTo:-> b]) > 0 {
        return False;
    }
    a +>:LinksTo():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:LinksTo:-> b]) == 0 {
        return False;
    }
    for e in [edge a ->:LinksTo:-> b] {
        del e;
    }
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = _find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    seen: dict[str, Note] = {};
    seen[jid(start)] = start;
    frontier: list[Note] = [start];
    result: list[Note] = [];
    d = 0;
    while d < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for m in [n ->:LinksTo:->] {
                if jid(m) not in seen {
                    seen[jid(m)] = m;
                    result.append(m);
                    next_frontier.append(m);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    titles = [n.title for n in result];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
