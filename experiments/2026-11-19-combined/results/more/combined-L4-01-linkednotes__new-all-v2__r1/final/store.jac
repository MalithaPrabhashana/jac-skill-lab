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

def by_title_lower(s: NoteSummary) -> str {
    return s.title.lower();
}

def outgoing(n: Note) -> list[Note] {
    return [n ->:LinksTo:->];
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
    return sorted(summaries, key=by_title_lower);
}

def:protect get_note(note_id: str) -> NoteView | None {
    target: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            target = n;
        }
    }
    if target is None {
        return None;
    }
    outs = [NoteSummary(id=jid(m), title=m.title) for m in [target ->:LinksTo:->]];
    ins = [NoteSummary(id=jid(m), title=m.title) for m in [target <-:LinksTo:<-]];
    outs = sorted(outs, key=by_title_lower);
    ins = sorted(ins, key=by_title_lower);
    return NoteView(id=jid(target), title=target.title, body=target.body, links_out=outs, backlinks=ins);
}

def:protect delete_note(note_id: str) -> bool {
    target: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            target = n;
        }
    }
    if target is None {
        return False;
    }
    del [edge target ->:LinksTo:->];
    del [edge target <-:LinksTo:<-];
    del target;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    if from_id == to_id {
        return False;
    }
    from_node: Note | None = None;
    to_node: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == from_id {
            from_node = n;
        }
        if jid(n) == to_id {
            to_node = n;
        }
    }
    if from_node is None or to_node is None {
        return False;
    }
    if to_node in [from_node ->:LinksTo:->] {
        return False;
    }
    from_node +>:LinksTo():+> to_node;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_node: Note | None = None;
    to_node: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == from_id {
            from_node = n;
        }
        if jid(n) == to_id {
            to_node = n;
        }
    }
    if from_node is None or to_node is None {
        return False;
    }
    neighbors = [from_node ->:LinksTo:->];
    edges = [edge from_node ->:LinksTo:->];
    found = False;
    i = 0;
    while i < len(neighbors) {
        if jid(neighbors[i]) == jid(to_node) {
            del edges[i];
            found = True;
        }
        i += 1;
    }
    return found;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    if depth < 1 {
        return [];
    }
    start: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            start = n;
        }
    }
    if start is None {
        return [];
    }
    visited: dict[str, int] = {};
    frontier: list[Note] = [start];
    visited[jid(start)] = 0;
    dist = 0;
    while dist < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nb in outgoing(cur) {
                nid = jid(nb);
                if nid not in visited {
                    visited[nid] = dist + 1;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        dist += 1;
    }
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        nid = jid(n);
        if nid in visited and nid != jid(start) {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
