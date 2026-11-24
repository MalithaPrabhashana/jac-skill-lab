node Note {
    has title: str = "";
    has body: str = "";
}

edge LinksTo: Note --> Note {}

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

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def to_summary(n: Note) -> NoteSummary {
    return NoteSummary(id=jid(n), title=n.title);
}

def sort_summaries(items: list[NoteSummary]) -> list[NoteSummary] {
    return sorted(items, key=lambda (s: NoteSummary) { s.title.lower(); });
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean_title = title.strip();
    clean_body = body.strip();
    if not clean_title {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == clean_title.lower() {
            return None;
        }
    }
    note = root ++> Note(title=clean_title, body=clean_body);
    return to_summary(note);
}

def:protect list_notes -> list[NoteSummary] {
    return sort_summaries([to_summary(n) for n in [root -->][?:Note]]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = find_note(note_id);
    if note is None {
        return None;
    }
    outs = [to_summary(n) for n in [note ->:LinksTo:->]];
    ins = [to_summary(n) for n in [note <-:LinksTo:<-]];
    return NoteView(
        id=jid(note),
        title=note.title,
        body=note.body,
        links_out=sort_summaries(outs),
        backlinks=sort_summaries(ins)
    );
}

def:protect delete_note(note_id: str) -> bool {
    note = find_note(note_id);
    if note is None {
        return False;
    }
    del [edge note ->:LinksTo:->];
    del [edge note <-:LinksTo:<-];
    del note;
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
    for n in [from_note ->:LinksTo:->] {
        if jid(n) == to_id {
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
    existing = [edge from_note ->:LinksTo:-> to_note];
    if not existing {
        return False;
    }
    del existing;
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    note = find_note(note_id);
    if note is None or depth < 1 {
        return [];
    }
    seen: dict[str, bool] = {jid(note): True};
    titles: list[str] = [];
    frontier = [note];
    level = 0;
    while level < depth and frontier {
        next_frontier: list[Note] = [];
        for n in frontier {
            for nxt in [n ->:LinksTo:->] {
                nid = jid(nxt);
                if nid not in seen {
                    seen[nid] = True;
                    titles.append(nxt.title);
                    next_frontier.append(nxt);
                }
            }
        }
        frontier = next_frontier;
        level += 1;
    }
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
