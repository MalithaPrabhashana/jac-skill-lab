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

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def sort_summaries(items: list[NoteSummary]) -> list[NoteSummary] {
    return sorted(items, key=lambda (s: NoteSummary) -> str { return s.title.lower(); });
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
    created: Note = root ++> Note(title=t, body=b);
    return to_summary(created);
}

def:protect list_notes() -> list[NoteSummary] {
    return sort_summaries([to_summary(n) for n in [root -->][?:Note]]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    outs = sort_summaries([to_summary(t) for t in [n ->:LinksTo:->]]);
    ins = sort_summaries([to_summary(f) for f in [n <-:LinksTo:<-]]);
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
    f = find_note(from_id);
    t = find_note(to_id);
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
    f = find_note(from_id);
    t = find_note(to_id);
    if f is None or t is None {
        return False;
    }
    edges = [edge f ->:LinksTo:-> t];
    if len(edges) == 0 {
        return False;
    }
    del [edge f ->:LinksTo:-> t];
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
    start_id = jid(start);
    visited: dict[str, Note] = {};
    frontier: list[Note] = [start];
    level: int = 0;
    while level < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid == start_id {
                    continue;
                }
                if nid not in visited {
                    visited[nid] = nb;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        level += 1;
    }
    titles = [n.title for n in visited.values()];
    return sorted(titles, key=lambda (s: str) -> str { return s.lower(); });
}
