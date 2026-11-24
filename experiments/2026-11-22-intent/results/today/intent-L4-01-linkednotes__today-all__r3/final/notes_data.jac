"""LinkedNotes - server-side note graph.

Notes live as `Note` nodes hanging off each user's own root, so every
endpoint here is per-user private data. Notes link to each other through
typed `LinkedTo` edges; `related_notes` walks that link graph breadth-first
to surface both directly linked notes and notes reached only through other
notes.
"""

import from datetime { datetime }

node Note {
    has title: str = "",
        content: str = "",
        created_at: str = "",
        updated_at: str = "";
}

edge LinkedTo: Note --> Note {
    has target_id: str = "";
}

obj NoteSummaryView {
    has id: str,
        title: str,
        snippet: str,
        updated_at: str,
        link_count: int;
}

obj NoteDetailView {
    has id: str,
        title: str,
        content: str,
        created_at: str,
        updated_at: str;
}

obj RelatedNoteView {
    has id: str,
        title: str,
        snippet: str,
        distance: int;
}

def current_timestamp -> str {
    return datetime.utcnow().isoformat();
}

def make_snippet(content: str) -> str {
    text = content.strip();
    if len(text) <= 140 {
        return text;
    }
    return text[:140] + "...";
}

def find_owned_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def are_linked(a: Note, b: Note) -> bool {
    aid = jid(a);
    bid = jid(b);
    out_match = [a ->:LinkedTo:target_id == bid:->];
    in_match = [b ->:LinkedTo:target_id == aid:->];
    return len(out_match) > 0 or len(in_match) > 0;
}

def to_detail_view(n: Note) -> NoteDetailView {
    return NoteDetailView(
        id=jid(n), title=n.title, content=n.content,
        created_at=n.created_at, updated_at=n.updated_at
    );
}

def to_summary_view(n: Note) -> NoteSummaryView {
    link_count = len([n ->:LinkedTo:->]) + len([n <-:LinkedTo:<-]);
    return NoteSummaryView(
        id=jid(n), title=n.title, snippet=make_snippet(n.content),
        updated_at=n.updated_at, link_count=link_count
    );
}

def:protect list_notes -> list[NoteSummaryView] {
    notes = [root -->][?:Note];
    views = [to_summary_view(n) for n in notes];
    views.sort(key=lambda (v: NoteSummaryView) { v.updated_at; }, reverse=True);
    return views;
}

def:protect get_note(note_id: str) -> NoteDetailView | None {
    n = find_owned_note(note_id);
    if n is None {
        return None;
    }
    return to_detail_view(n);
}

def:protect create_note(title: str, content: str) -> NoteDetailView {
    now = current_timestamp();
    n = root ++> Note(title=title, content=content, created_at=now, updated_at=now);
    return to_detail_view(n);
}

def:protect update_note(note_id: str, title: str, content: str) -> NoteDetailView | None {
    n = find_owned_note(note_id);
    if n is None {
        return None;
    }
    n.title = title;
    n.content = content;
    n.updated_at = current_timestamp();
    return to_detail_view(n);
}

def:protect delete_note(note_id: str) -> bool {
    n = find_owned_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link_notes(note_id: str, target_id: str) -> bool {
    a = find_owned_note(note_id);
    b = find_owned_note(target_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    if are_linked(a, b) {
        return True;
    }
    a +>:LinkedTo(target_id=jid(b)):+> b;
    return True;
}

def:protect unlink_notes(note_id: str, target_id: str) -> bool {
    a = find_owned_note(note_id);
    b = find_owned_note(target_id);
    if a is None or b is None {
        return False;
    }
    aid = jid(a);
    bid = jid(b);
    del [edge a ->:LinkedTo:target_id == bid:->];
    del [edge b ->:LinkedTo:target_id == aid:->];
    return True;
}

def:protect related_notes(note_id: str) -> list[RelatedNoteView] {
    notes = [root -->][?:Note];
    note_map: dict[str, Note] = {};
    for n in notes {
        note_map[jid(n)] = n;
    }
    if note_id not in note_map {
        return [];
    }

    visited: dict[str, int] = {note_id: 0};
    order: list[str] = [];
    queue: list[Note] = [note_map[note_id]];
    max_depth = 8;

    while len(queue) > 0 {
        current = queue.pop(0);
        dist = visited[jid(current)];
        if dist < max_depth {
            neighbors = [current ->:LinkedTo:->] + [current <-:LinkedTo:<-];
            for nb in neighbors {
                nid = jid(nb);
                if nid in note_map and nid not in visited {
                    visited[nid] = dist + 1;
                    order.append(nid);
                    queue.append(nb);
                }
            }
        }
    }

    results: list[RelatedNoteView] = [];
    for nid in order {
        n = note_map[nid];
        results.append(RelatedNoteView(
            id=nid, title=n.title, snippet=make_snippet(n.content), distance=visited[nid]
        ));
    }
    return results;
}
