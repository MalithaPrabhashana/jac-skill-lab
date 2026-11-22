node Note {
    has title: str,
        body: str;
}

edge LinkedTo: Note --> Note {}

obj RelatedNotes {
    has direct: list[Note] = [],
        indirect: list[Note] = [];
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect create_note(title: str, body: str) -> Note | None {
    t = title.strip();
    if not t {
        return None;
    }
    return root ++> Note(title=t, body=body.strip());
}

def:protect list_notes -> list[Note] {
    notes = [root -->][?:Note];
    return notes[::-1];
}

def:protect get_note(note_id: str) -> Note | None {
    return find_note(note_id);
}

def:protect update_note(note_id: str, title: str, body: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    t = title.strip();
    if not t {
        return False;
    }
    n.title = t;
    n.body = body.strip();
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    if note_id == other_id {
        return False;
    }
    a = find_note(note_id);
    b = find_note(other_id);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:LinkedTo:-> b]) > 0 {
        return False;
    }
    a +>:LinkedTo():+> b;
    b +>:LinkedTo():+> a;
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    a = find_note(note_id);
    b = find_note(other_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinkedTo:-> b];
    del [edge b ->:LinkedTo:-> a];
    return True;
}

def:protect linked_notes(note_id: str) -> list[Note] {
    n = find_note(note_id);
    if n is None {
        return [];
    }
    return [n ->:LinkedTo:->];
}

def:protect other_notes(note_id: str) -> list[Note] {
    n = find_note(note_id);
    linked: list[Note] = [];
    if n is not None {
        linked = [n ->:LinkedTo:->];
    }
    linked_ids: dict[str, bool] = {};
    for l in linked {
        linked_ids[jid(l)] = True;
    }
    out: list[Note] = [];
    for cand in [root -->][?:Note] {
        if jid(cand) != note_id and jid(cand) not in linked_ids {
            out.append(cand);
        }
    }
    return out;
}

def:protect related_notes(note_id: str) -> RelatedNotes {
    n = find_note(note_id);
    if n is None {
        return RelatedNotes(direct=[], indirect=[]);
    }
    direct = [n ->:LinkedTo:->];
    visited: dict[str, bool] = {};
    visited[jid(n)] = True;
    for d in direct {
        visited[jid(d)] = True;
    }
    frontier = direct;
    indirect: list[Note] = [];
    while len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for f in frontier {
            for nb in [f ->:LinkedTo:->] {
                if jid(nb) not in visited {
                    visited[jid(nb)] = True;
                    indirect.append(nb);
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return RelatedNotes(direct=direct, indirect=indirect);
}
