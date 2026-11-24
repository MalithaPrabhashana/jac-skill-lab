import from datetime { datetime }

obj NoteView {
    has id: str;
    has title: str;
    has content: str;
    has created_at: str;
    has updated_at: str;
}

obj RelatedNoteView {
    has id: str;
    has title: str;
    has updated_at: str;
    has hops: int;
}

node Note {
    has title: str = "";
    has content: str = "";
    has created_at: str = "";
    has updated_at: str = "";

    def to_view -> NoteView {
        return NoteView(
            id=jid(self), title=self.title, content=self.content,
            created_at=self.created_at, updated_at=self.updated_at
        );
    }
}

edge Link: Note --> Note {}

def iso_now -> str {
    return datetime.utcnow().isoformat();
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect create_note(title: str, content: str) -> NoteView {
    now = iso_now();
    note = root ++> Note(title=title, content=content, created_at=now, updated_at=now);
    return note.to_view();
}

def:protect list_notes -> list[NoteView] {
    views = [n.to_view() for n in [root -->][?:Note]];
    views.sort(key=lambda (v: NoteView) { v.updated_at; }, reverse=True);
    return views;
}

def:protect get_note(note_id: str) -> NoteView | None {
    note = find_note(note_id);
    if note is None {
        return None;
    }
    return note.to_view();
}

def:protect update_note(note_id: str, title: str, content: str) -> NoteView | None {
    note = find_note(note_id);
    if note is None {
        return None;
    }
    note.title = title;
    note.content = content;
    note.updated_at = iso_now();
    return note.to_view();
}

def:protect delete_note(note_id: str) -> bool {
    note = find_note(note_id);
    if note is None {
        return False;
    }
    del note;
    return True;
}

def:protect link_notes(note_id: str, target_id: str) -> bool {
    a = find_note(note_id);
    b = find_note(target_id);
    if a is None or b is None or jid(a) == jid(b) {
        return False;
    }
    existing_ids = [jid(x) for x in [a ->:Link:->]];
    if jid(b) not in existing_ids {
        a +>:Link():+> b;
        b +>:Link():+> a;
    }
    return True;
}

def:protect unlink_notes(note_id: str, target_id: str) -> bool {
    a = find_note(note_id);
    b = find_note(target_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:Link:-> b];
    del [edge b ->:Link:-> a];
    return True;
}

def:protect related_notes(note_id: str, max_hops: int = 4) -> list[RelatedNoteView] {
    origin = find_note(note_id);
    if origin is None {
        return [];
    }
    max_hops = int(max_hops);
    origin_id = jid(origin);
    hops_of: dict[str, int] = {origin_id: 0};
    nodes_of: dict[str, Note] = {origin_id: origin};
    frontier: list[Note] = [origin];
    hop = 0;
    while frontier and hop < max_hops {
        hop += 1;
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:Link:->] {
                nid = jid(nb);
                if nid not in hops_of {
                    hops_of[nid] = hop;
                    nodes_of[nid] = nb;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    out: list[RelatedNoteView] = [];
    for (nid, h) in hops_of.items() {
        if nid == origin_id {
            continue;
        }
        n = nodes_of[nid];
        out.append(RelatedNoteView(id=nid, title=n.title, updated_at=n.updated_at, hops=h));
    }
    out.sort(key=lambda (v: RelatedNoteView) { v.hops; });
    return out;
}
