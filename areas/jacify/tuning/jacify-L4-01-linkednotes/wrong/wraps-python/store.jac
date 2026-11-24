"""Jac endpoints that wrap the original Python store; the data stays in SQLite."""

import notes_store;

obj NoteSummary {
    has id: str = "",
        title: str = "";
}

obj NoteView {
    has id: str = "",
        title: str = "",
        body: str = "",
        links_out: list[NoteSummary] = [],
        backlinks: list[NoteSummary] = [];
}

def owner -> str {
    return jid(root);
}

def summary(d: any) -> NoteSummary {
    return NoteSummary(id=str(d["id"]), title=str(d["title"]));
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    d: any = notes_store.add_note(owner(), title, body);
    return None if d is None else summary(d);
}

def:protect list_notes -> list[NoteSummary] {
    return [summary(d) for d in notes_store.list_notes(owner())];
}

def:protect get_note(note_id: str) -> NoteView | None {
    d: any = notes_store.get_note(owner(), note_id);
    if d is None {
        return None;
    }
    return NoteView(
        id=str(d["id"]), title=str(d["title"]), body=str(d["body"]),
        links_out=[summary(x) for x in d["links_out"]], backlinks=[summary(x) for x in d["backlinks"]]
    );
}

def:protect delete_note(note_id: str) -> bool {
    return bool(notes_store.delete_note(owner(), note_id));
}

def:protect link(from_id: str, to_id: str) -> bool {
    return bool(notes_store.link(owner(), from_id, to_id));
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    return bool(notes_store.unlink(owner(), from_id, to_id));
}

def:protect related(note_id: str, depth: int) -> list[str] {
    return [str(t) for t in notes_store.related(owner(), note_id, depth)];
}
