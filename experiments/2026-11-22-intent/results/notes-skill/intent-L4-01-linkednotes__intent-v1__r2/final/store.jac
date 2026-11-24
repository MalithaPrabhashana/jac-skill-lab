node Note {
    has title: str,
        content: str;
}

edge LinkedTo: Note --> Note {}

obj RelatedResult {
    has direct: list[Note] = [];
    has indirect: list[Note] = [];
}

def:protect create_note(title: str, content: str) -> Note | None {
    if not title.strip() {
        return None;
    }
    return root ++> Note(title=title.strip(), content=content);
}

def:protect update_note(note_id: str, title: str, content: str) -> bool {
    if not title.strip() {
        return False;
    }
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.content = content;
            return True;
        }
    }
    return False;
}

def:protect delete_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

walker:protect ListNotes {
    has reports: list[Note] = [];
    can start with Root entry { visit [-->][?:Note]; }
    can each with Note entry { report here; }
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    if note_id == other_id {
        return False;
    }
    a = get_note(note_id);
    b = get_note(other_id);
    if a is None or b is None {
        return False;
    }
    if b in [a ->:LinkedTo:->] {
        return True;
    }
    a +>:LinkedTo():+> b;
    b +>:LinkedTo():+> a;
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    a = get_note(note_id);
    b = get_note(other_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinkedTo:-> b];
    del [edge b ->:LinkedTo:-> a];
    return True;
}

def:protect list_linkable_notes(note_id: str) -> list[Note] {
    cur = get_note(note_id);
    linked: list[Note] = [];
    if cur is not None {
        linked = [n for n in [cur ->:LinkedTo:->]];
    }
    result: list[Note] = [];
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            continue;
        }
        if n in linked {
            continue;
        }
        result.append(n);
    }
    return result;
}

def:protect _linked_neighbors(n: Note) -> list[Note] {
    return [x for x in [n ->:LinkedTo:->]];
}

def:protect get_related(note_id: str) -> RelatedResult {
    start = get_note(note_id);
    if start is None {
        return RelatedResult(direct=[], indirect=[]);
    }
    direct: list[Note] = [n for n in [start ->:LinkedTo:->]];
    visited: list[Note] = [start];
    for n in direct {
        visited.append(n);
    }
    indirect: list[Note] = [];
    frontier: list[Note] = direct;
    while len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            neighbors: list[Note] = _linked_neighbors(cur);
            for neigh in neighbors {
                if neigh in visited {
                    continue;
                }
                visited.append(neigh);
                indirect.append(neigh);
                next_frontier.append(neigh);
            }
        }
        frontier = next_frontier;
    }
    return RelatedResult(direct=direct, indirect=indirect);
}
