import from datetime { datetime }

node Note {
    has title: str = "Untitled";
    has content: str = "";
    has created_at: str = "";
    has updated_at: str = "";
}

edge LinkedTo: Note --> Note {}

obj NoteSummaryView {
    has id: str;
    has title: str;
    has updated_at: str;
}

obj NoteView {
    has id: str;
    has title: str;
    has content: str;
    has created_at: str;
    has updated_at: str;
    has linked_ids: list[str] = [];
}

obj RelatedNoteView {
    has id: str;
    has title: str;
    has distance: int;
}

def now_str -> str {
    return datetime.utcnow().isoformat();
}

def find_owned_note(note_id: str) -> Note | None {
    try {
        target = jobj(note_id);
    } except Exception {
        return None;
    }
    if isinstance(target, Note) {
        for n in [root -->][?:Note] {
            if jid(n) == note_id {
                return target;
            }
        }
    }
    return None;
}

def note_to_view(note: Note) -> NoteView {
    neighbors = [note ->:LinkedTo:->] + [note <-:LinkedTo:<-];
    ids: list[str] = [];
    for n in neighbors {
        nid = jid(n);
        if nid not in ids {
            ids.append(nid);
        }
    }
    return NoteView(
        id=jid(note), title=note.title, content=note.content,
        created_at=note.created_at, updated_at=note.updated_at,
        linked_ids=ids
    );
}

def:protect list_notes -> list[NoteSummaryView] {
    notes = [root -->][?:Note];
    views = [NoteSummaryView(id=jid(n), title=n.title, updated_at=n.updated_at) for n in notes];
    views.sort(key=lambda (v: NoteSummaryView) { v.updated_at; }, reverse=True);
    return views;
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = find_owned_note(note_id);
    if note is None {
        return None;
    }
    return note_to_view(note);
}

def:protect create_note(title: str, content: str) -> NoteView {
    clean_title = title.strip();
    if not clean_title {
        clean_title = "Untitled";
    }
    ts = now_str();
    note = root ++> Note(title=clean_title, content=content, created_at=ts, updated_at=ts);
    return note_to_view(note);
}

def:protect update_note(note_id: str, title: str, content: str) -> NoteView | None {
    note = find_owned_note(note_id);
    if note is None {
        return None;
    }
    clean_title = title.strip();
    if not clean_title {
        clean_title = "Untitled";
    }
    note.title = clean_title;
    note.content = content;
    note.updated_at = now_str();
    return note_to_view(note);
}

def:protect delete_note(note_id: str) -> bool {
    note = find_owned_note(note_id);
    if note is None {
        return False;
    }
    del note;
    return True;
}

def:protect link_notes(note_id: str, target_id: str) -> bool {
    if note_id == target_id {
        return False;
    }
    note = find_owned_note(note_id);
    target = find_owned_note(target_id);
    if note is None or target is None {
        return False;
    }
    existing = [note ->:LinkedTo:->] + [note <-:LinkedTo:<-];
    for n in existing {
        if jid(n) == target_id {
            return True;
        }
    }
    note +>:LinkedTo():+> target;
    note.updated_at = now_str();
    return True;
}

def:protect unlink_notes(note_id: str, target_id: str) -> bool {
    note = find_owned_note(note_id);
    target = find_owned_note(target_id);
    if note is None or target is None {
        return False;
    }
    del [edge note ->:LinkedTo:-> target];
    del [edge target ->:LinkedTo:-> note];
    return True;
}

def:protect get_related_notes(note_id: str, max_depth: int = 3) -> list[RelatedNoteView] {
    origin = find_owned_note(note_id);
    if origin is None {
        return [];
    }

    distances: dict[str, int] = {};
    visited_notes: dict[str, Note] = {};
    distances[jid(origin)] = 0;
    frontier: list[Note] = [origin];
    depth = 0;

    while frontier and depth < max_depth {
        next_frontier: list[Note] = [];
        for current in frontier {
            neighbors = [current ->:LinkedTo:->] + [current <-:LinkedTo:<-];
            for nb in neighbors {
                nb_id = jid(nb);
                if nb_id not in distances {
                    distances[nb_id] = depth + 1;
                    visited_notes[nb_id] = nb;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
        depth += 1;
    }

    results = [
        RelatedNoteView(id=nid, title=visited_notes[nid].title, distance=distances[nid])
        for nid in visited_notes
    ];
    results.sort(key=lambda (r: RelatedNoteView) { (r.distance, r.title); });
    return results;
}
