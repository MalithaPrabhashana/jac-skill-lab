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
    notes = [root -->][?:Note];
    return sorted([to_summary(n) for n in notes], key=lambda (s: NoteSummary) -> str { return title_key(s.title); });
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    outs = [n ->:LinksTo:->];
    ins = [n <-:LinksTo:<-];
    links_out = sorted([to_summary(o) for o in outs], key=lambda (s: NoteSummary) -> str { return title_key(s.title); });
    backlinks = sorted([to_summary(i) for i in ins], key=lambda (s: NoteSummary) -> str { return title_key(s.title); });
    return NoteView(id=jid(n), title=n.title, body=n.body, links_out=links_out, backlinks=backlinks);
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
    existing = [from_n ->:LinksTo:-> to_n];
    if len(existing) > 0 {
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
    existing = [edge from_n ->:LinksTo:-> to_n];
    if len(existing) == 0 {
        return False;
    }
    del [edge from_n ->:LinksTo:-> to_n];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    n = find_note(note_id);
    if n is None or depth < 1 {
        return [];
    }
    seen: dict[str, int] = {};
    frontier: list[Note] = [n];
    seen[jid(n)] = 0;
    current_depth = 0;
    while current_depth < depth and len(frontier) > 0 {
        current_depth += 1;
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nb in [cur ->:LinksTo:->] {
                nid = jid(nb);
                if nid not in seen {
                    seen[nid] = current_depth;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    titles: list[str] = [];
    for nid in seen.keys() {
        if nid != jid(n) {
            other = find_note(nid);
            if other is not None {
                titles.append(other.title);
            }
        }
    }
    return sorted(titles, key=title_key);
}
