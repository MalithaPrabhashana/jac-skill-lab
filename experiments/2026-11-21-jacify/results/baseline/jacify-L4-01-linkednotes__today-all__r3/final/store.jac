# Notes and the links between them, per logged-in user.

node NoteNode {
    has title: str;
    has body: str;
}

edge LinkedTo: NoteNode --> NoteNode {}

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

def _summaries(notes: list[NoteNode]) -> list[NoteSummary] {
    ordered = sorted(notes, key=lambda (n: NoteNode) { n.title.lower(); });
    return [NoteSummary(id=jid(n), title=n.title) for n in ordered];
}

def _note_node(note_id: str) -> NoteNode | None {
    for n in [root -->][?:NoteNode] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    for n in [root -->][?:NoteNode] {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    new_note = root ++> NoteNode(title=clean, body=body.strip());
    return NoteSummary(id=jid(new_note), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return _summaries([root -->][?:NoteNode]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = _note_node(note_id);
    if note is None {
        return None;
    }
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=_summaries([note ->:LinkedTo:->]),
        backlinks=_summaries([note <-:LinkedTo:<-]),
    );
}

def:protect delete_note(note_id: str) -> bool {
    note = _note_node(note_id);
    if note is None {
        return False;
    }
    del note;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = _note_node(from_id);
    b = _note_node(to_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if [edge a ->:LinkedTo:-> b] {
        return False;
    }
    a +>:LinkedTo():+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = _note_node(from_id);
    b = _note_node(to_id);
    if a is None or b is None {
        return False;
    }
    if not [edge a ->:LinkedTo:-> b] {
        return False;
    }
    del [edge a ->:LinkedTo:-> b];
    return True;
}

# Titles of notes reachable by following links forwards, at most `depth` links away.
def:protect related(note_id: str, depth: int) -> list[str] {
    start = _note_node(note_id);
    if start is None or depth < 1 {
        return [];
    }
    start_id = jid(start);
    dist: dict[str, int] = {start_id: 0};
    nodes: dict[str, NoteNode] = {start_id: start};
    queue: list[NoteNode] = [start];
    while queue {
        cur = queue[0];
        queue = queue[1:];
        cur_id = jid(cur);
        if dist[cur_id] >= depth {
            continue;
        }
        for nxt in [cur ->:LinkedTo:->] {
            nid = jid(nxt);
            if nid not in dist {
                dist[nid] = dist[cur_id] + 1;
                nodes[nid] = nxt;
                queue = queue + [nxt];
            }
        }
    }
    titles = [nodes[nid].title for nid in dist if nid != start_id];
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
