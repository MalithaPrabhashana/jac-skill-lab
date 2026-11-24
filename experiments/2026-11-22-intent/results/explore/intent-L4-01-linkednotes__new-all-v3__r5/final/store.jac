node Note {
    has title: str = "",
        text: str = "";
}

edge LinkedTo: Note --> Note {}

obj RelatedNote {
    has note: Note,
        distance: int;
}

def _find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def _is_linked(a: Note, b: Note) -> bool {
    bid = jid(b);
    for nb in [a ->:LinkedTo:->] {
        if jid(nb) == bid { return True; }
    }
    return False;
}

def _remove_edge(a: Note, b: Note) -> None {
    bid = jid(b);
    nodes = [a ->:LinkedTo:->];
    edges = [edge a ->:LinkedTo:->];
    i = 0;
    while i < len(nodes) {
        if jid(nodes[i]) == bid {
            del edges[i];
        }
        i += 1;
    }
}

def:protect add_note(title: str, text: str) -> Note | None {
    t = title.strip();
    if not t { return None; }
    return root ++> Note(title=t, text=text.strip());
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect get_note(note_id: str) -> Note | None {
    return _find_note(note_id);
}

def:protect update_note(note_id: str, title: str, text: str) -> bool {
    t = title.strip();
    if not t { return False; }
    n = _find_note(note_id);
    if n is None { return False; }
    n.title = t;
    n.text = text.strip();
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = _find_note(note_id);
    if n is None { return False; }
    del n;
    return True;
}

def:protect link_notes(id1: str, id2: str) -> bool {
    if id1 == id2 { return False; }
    a = _find_note(id1);
    b = _find_note(id2);
    if a is None or b is None { return False; }
    if _is_linked(a, b) { return True; }
    a +>:LinkedTo():+> b;
    b +>:LinkedTo():+> a;
    return True;
}

def:protect unlink_notes(id1: str, id2: str) -> bool {
    a = _find_note(id1);
    b = _find_note(id2);
    if a is None or b is None { return False; }
    _remove_edge(a, b);
    _remove_edge(b, a);
    return True;
}

def:protect direct_links(note_id: str) -> list[Note] {
    n = _find_note(note_id);
    if n is None { return []; }
    return [n ->:LinkedTo:->];
}

def:protect linkable_notes(note_id: str) -> list[Note] {
    start = _find_note(note_id);
    if start is None { return []; }
    linked_ids = [jid(n) for n in [start ->:LinkedTo:->]];
    result: list[Note] = [];
    for n in [root -->][?:Note] {
        nid = jid(n);
        if nid == note_id { continue; }
        if nid in linked_ids { continue; }
        result.append(n);
    }
    return result;
}

def:protect related_notes(note_id: str) -> list[RelatedNote] {
    start = _find_note(note_id);
    if start is None { return []; }
    seen: dict[str, int] = {jid(start): 0};
    frontier: list[Note] = [start];
    result: list[RelatedNote] = [];
    depth = 0;
    while len(frontier) > 0 and depth < 12 {
        depth += 1;
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinkedTo:->] {
                nid = jid(nb);
                if nid in seen { continue; }
                seen[nid] = depth;
                result.append(RelatedNote(note=nb, distance=depth));
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
    }
    return result;
}
