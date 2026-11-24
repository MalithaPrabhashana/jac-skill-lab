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

def _sort_summaries(items: list[NoteSummary]) -> list[NoteSummary] {
    return sorted(items, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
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
    return _to_summary(made);
}

def:protect list_notes -> list[NoteSummary] {
    return _sort_summaries([_to_summary(n) for n in [root -->][?:Note]]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = _find_note(note_id);
    if n is None {
        return None;
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=_sort_summaries([_to_summary(x) for x in [n ->:LinksTo:->]]),
        backlinks=_sort_summaries([_to_summary(x) for x in [n <-:LinksTo:<-]])
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = _find_note(note_id);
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
    a = _find_note(from_id);
    b = _find_note(to_id);
    if a is None or b is None {
        return False;
    }
    if b in [a ->:LinksTo:->] {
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
    if b not in [a ->:LinksTo:->] {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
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
    visited: list[str] = [jid(start)];
    frontier: list[Note] = [start];
    result: list[str] = [];
    d = 0;
    while d < depth and frontier {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                nid = jid(nxt);
                if nid not in visited {
                    visited.append(nid);
                    next_frontier.append(nxt);
                    result.append(nxt.title);
                }
            }
        }
        frontier = next_frontier;
        d += 1;
    }
    return sorted(result, key=lambda (t: str) -> str { return t.lower(); });
}
