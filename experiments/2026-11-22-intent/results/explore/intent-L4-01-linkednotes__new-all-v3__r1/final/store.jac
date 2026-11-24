node Note {
    has title: str = "Untitled",
        content: str = "";
}

edge LinksTo: Note --> Note {}

obj RelatedNote {
    has id: str,
        title: str,
        depth: int;
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect create_note(title: str, content: str) -> Note {
    t = title.strip();
    if not t {
        t = "Untitled";
    }
    return root ++> Note(title=t, content=content);
}

def:protect update_note(note_id: str, title: str, content: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    t = title.strip();
    if not t {
        t = "Untitled";
    }
    n.title = t;
    n.content = content;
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

def:protect link_notes(note_id_a: str, note_id_b: str) -> bool {
    if note_id_a == note_id_b {
        return False;
    }
    a = find_note(note_id_a);
    b = find_note(note_id_b);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:LinksTo:-> b]) == 0 {
        a +>:LinksTo():+> b;
        b +>:LinksTo():+> a;
    }
    return True;
}

def:protect unlink_notes(note_id_a: str, note_id_b: str) -> bool {
    a = find_note(note_id_a);
    b = find_note(note_id_b);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    del [edge b ->:LinksTo:-> a];
    return True;
}

def:protect direct_links(note_id: str) -> list[Note] {
    n = find_note(note_id);
    if n is None {
        return [];
    }
    return [n ->:LinksTo:->];
}

def:protect related_notes(note_id: str) -> list[RelatedNote] {
    start = find_note(note_id);
    if start is None {
        return [];
    }
    visited: dict[str, int] = {};
    visited[note_id] = 0;
    frontier: list[Note] = [start];
    result: list[RelatedNote] = [];
    depth = 0;
    while len(frontier) > 0 {
        depth += 1;
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:LinksTo:->] {
                nid = jid(nb);
                if nid not in visited {
                    visited[nid] = depth;
                    result.append(RelatedNote(id=nid, title=nb.title, depth=depth));
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    return result;
}
