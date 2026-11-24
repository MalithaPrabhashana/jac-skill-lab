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

def title_key(s: str) -> str {
    return s.lower();
}

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def sorted_summaries(notes: list[Note]) -> list[NoteSummary]{
    ordered = sorted(notes, key=lambda (n: Note) -> str { return title_key(n.title); });
    return [to_summary(n) for n in ordered];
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

def:protect list_notes -> list[NoteSummary] {
    return sorted_summaries([root -->][?:Note]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    outs = sorted_summaries([n ->:LinksTo:->]);
    ins = sorted_summaries([n <-:LinksTo:<-]);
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
    from_note = find_note(from_id);
    to_note = find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    for existing in [from_note ->:LinksTo:->] {
        if jid(existing) == to_id {
            return False;
        }
    }
    from_note +>:LinksTo():+> to_note;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    from_note = find_note(from_id);
    to_note = find_note(to_id);
    if from_note is None or to_note is None {
        return False;
    }
    found = False;
    for existing in [from_note ->:LinksTo:->] {
        if jid(existing) == to_id {
            found = True;
        }
    }
    if not found {
        return False;
    }
    del [edge from_note ->:LinksTo:-> to_note];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = find_note(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[str, int] = {};
    frontier: list[Note] = [start];
    current_depth = 0;
    while frontier and current_depth < depth {
        current_depth += 1;
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nxt in [cur ->:LinksTo:->] {
                nid = jid(nxt);
                if nid == note_id {
                    continue;
                }
                if nid in dist {
                    continue;
                }
                dist[nid] = current_depth;
                next_frontier.append(nxt);
            }
        }
        frontier = next_frontier;
    }
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if jid(n) in dist {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return title_key(t); });
}
