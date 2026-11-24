import from datetime { datetime }

node Note {
    has title: str = "";
    has text: str = "";
    has created_at: str = "";
}

edge LinksTo: Note --> Note {}

obj RelatedResult {
    has direct: list[Note] = [];
    has indirect: list[Note] = [];
}

def:protect create_note(title: str, text: str) -> Note | None {
    t = title.strip();
    if not t {
        return None;
    }
    return root ++> Note(title=t, text=text.strip(), created_at=str(datetime.now()));
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect update_note(note_id: str, title: str, text: str) -> bool {
    n = get_note(note_id);
    if n is None {
        return False;
    }
    t = title.strip();
    if not t {
        return False;
    }
    n.title = t;
    n.text = text.strip();
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = get_note(note_id);
    if n is None {
        return False;
    }
    del [edge n ->:LinksTo:->];
    del [edge n <-:LinksTo:<-];
    del n;
    return True;
}

def are_linked(a: Note, b: Note) -> bool {
    return len([edge a ->:LinksTo:-> b]) > 0 or len([edge b ->:LinksTo:-> a]) > 0;
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    a = get_note(note_id);
    b = get_note(other_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if are_linked(a, b) {
        return True;
    }
    a +>:LinksTo():+> b;
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    a = get_note(note_id);
    b = get_note(other_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    del [edge b ->:LinksTo:-> a];
    return True;
}

def:protect get_linked_notes(note_id: str) -> list[Note] {
    n = get_note(note_id);
    if n is None {
        return [];
    }
    linked: list[Note] = [];
    ids: list[str] = [];
    for x in [n ->:LinksTo:->] {
        linked.append(x);
        ids.append(jid(x));
    }
    for x in [n <-:LinksTo:<-] {
        if jid(x) not in ids {
            linked.append(x);
            ids.append(jid(x));
        }
    }
    return linked;
}

def:protect get_related_notes(note_id: str) -> RelatedResult | None {
    start = get_note(note_id);
    if start is None {
        return None;
    }
    seen: list[str] = [jid(start)];
    direct: list[Note] = [];
    indirect: list[Note] = [];
    frontier: list[Note] = [start];
    depth = 0;
    while frontier and depth < 6 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            neighbors: list[Note] = get_linked_notes(jid(cur));
            for nb in neighbors {
                nid = jid(nb);
                if nid in seen {
                    continue;
                }
                seen.append(nid);
                if depth == 0 {
                    direct.append(nb);
                } else {
                    indirect.append(nb);
                }
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
        depth += 1;
    }
    return RelatedResult(direct=direct, indirect=indirect);
}
