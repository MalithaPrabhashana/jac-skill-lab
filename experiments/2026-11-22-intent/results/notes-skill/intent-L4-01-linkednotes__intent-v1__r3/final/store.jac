import time;

node Note {
    has title: str;
    has content: str;
    has created_at: float = 0.0;
    has updated_at: float = 0.0;
}

edge LinkedTo: Note --> Note {}

obj RelatedNotes {
    has direct: list[Note] = [];
    has indirect: list[Note] = [];
}

def:protect create_note(title: str, content: str) -> Note | None {
    t: str = title.strip();
    if not t {
        return None;
    }
    now: float = time.time();
    return root ++> Note(title=t, content=content.strip(), created_at=now, updated_at=now);
}

def:protect list_notes -> list[Note] {
    notes: list[Note] = [root -->][?:Note];
    return sorted(notes, key=lambda (n: Note) -> float { return -n.updated_at; });
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect update_note(note_id: str, title: str, content: str) -> Note | None {
    n: Note | None = get_note(note_id);
    if n is None {
        return None;
    }
    t: str = title.strip();
    if not t {
        return None;
    }
    n.title = t;
    n.content = content.strip();
    n.updated_at = time.time();
    return n;
}

def:protect delete_note(note_id: str) -> bool {
    n: Note | None = get_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect are_linked(a: Note, b: Note) -> bool {
    return len([a ->:LinkedTo:-> b]) > 0;
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    a: Note | None = get_note(note_id);
    b: Note | None = get_note(other_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if not are_linked(a, b) {
        a +>:LinkedTo:+> b;
        b +>:LinkedTo:+> a;
    }
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    a: Note | None = get_note(note_id);
    b: Note | None = get_note(other_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinkedTo:-> b];
    del [edge b ->:LinkedTo:-> a];
    return True;
}

def:protect get_related_notes(note_id: str) -> RelatedNotes | None {
    start: Note | None = get_note(note_id);
    if start is None {
        return None;
    }
    visited_ids: list[str] = [jid(start)];
    direct: list[Note] = [start ->:LinkedTo:->];
    for d in direct {
        visited_ids.append(jid(d));
    }
    frontier: list[Note] = direct;
    indirect: list[Note] = [];
    while len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinkedTo:->] {
                if jid(nb) not in visited_ids {
                    visited_ids.append(jid(nb));
                    indirect.append(nb);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return RelatedNotes(direct=direct, indirect=indirect);
}
