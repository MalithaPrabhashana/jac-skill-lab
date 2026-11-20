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

def title_key(t: str) -> str {
    return t.lower();
}

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean_title = title.strip();
    clean_body = body.strip();
    if not clean_title {
        return None;
    }
    for n in [root -->][?:Note] {
        if title_key(n.title) == title_key(clean_title) {
            return None;
        }
    }
    made: Note = root ++> Note(title=clean_title, body=clean_body);
    return to_summary(made);
}

def:protect list_notes() -> list[NoteSummary] {
    notes = [root -->][?:Note];
    notes = sorted(notes, key=lambda (n: Note) -> str { return title_key(n.title); });
    return [to_summary(n) for n in notes];
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    outs = [n ->:LinksTo:->];
    ins = [n <-:LinksTo:<-];
    outs = sorted(outs, key=lambda (x: Note) -> str { return title_key(x.title); });
    ins = sorted(ins, key=lambda (x: Note) -> str { return title_key(x.title); });
    return NoteView(
        id=jid(n),
        title=n.title,
        body=n.body,
        links_out=[to_summary(x) for x in outs],
        backlinks=[to_summary(x) for x in ins]
    );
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
    from_n = find_note(from_id);
    to_n = find_note(to_id);
    if from_n is None or to_n is None {
        return False;
    }
    if to_n in [from_n ->:LinksTo:->] {
        return False;
    }
    from_n +>:LinksTo():+> to_n;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_n = find_note(from_id);
    to_n = find_note(to_id);
    if from_n is None or to_n is None {
        return False;
    }
    if to_n not in [from_n ->:LinksTo:->] {
        return False;
    }
    del [edge from_n ->:LinksTo:-> to_n];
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
    seen: dict[str, Note] = {};
    frontier: list[Note] = [start];
    cur_depth = 0;
    while cur_depth < depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                nid = jid(nxt);
                if nid == jid(start) or nid in seen {
                    continue;
                }
                seen[nid] = nxt;
                next_frontier.append(nxt);
            }
        }
        frontier = next_frontier;
        cur_depth += 1;
    }
    titles = [seen[k].title for k in seen];
    return sorted(titles, key=lambda (t: str) -> str { return title_key(t); });
}
