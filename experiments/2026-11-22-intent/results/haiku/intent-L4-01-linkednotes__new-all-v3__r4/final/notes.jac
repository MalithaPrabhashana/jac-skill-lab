import from store {
    create_note, update_note, delete_note, get_user_notes,
    get_note, link_notes, unlink_notes, get_related_notes
}

obj NoteData {
    has id: str,
        title: str,
        content: str,
        created_at: int,
        updated_at: int;
}

obj CreateNoteRequest {
    has title: str,
        content: str;
}

obj UpdateNoteRequest {
    has title: str,
        content: str;
}

obj LinkNoteRequest {
    has to_note_id: str;
}

def:pub create_note_handler(user_id: str, req: CreateNoteRequest) -> NoteData | None {
    note = create_note(user_id, req.title, req.content);
    if note is None {
        return None;
    }
    return NoteData(
        id=jid(note),
        title=note.title,
        content=note.content,
        created_at=note.created_at,
        updated_at=note.updated_at
    );
}

def:pub list_notes_handler(user_id: str) -> list[NoteData] {
    notes = get_user_notes(user_id);
    return [
        NoteData(
            id=jid(n),
            title=n.title,
            content=n.content,
            created_at=n.created_at,
            updated_at=n.updated_at
        )
        for n in notes
    ];
}

def:pub get_note_handler(note_id: str) -> NoteData | None {
    note = get_note(note_id);
    if note is None {
        return None;
    }
    return NoteData(
        id=jid(note),
        title=note.title,
        content=note.content,
        created_at=note.created_at,
        updated_at=note.updated_at
    );
}

def:pub update_note_handler(note_id: str, req: UpdateNoteRequest) -> bool {
    return update_note(note_id, req.title, req.content);
}

def:pub delete_note_handler(note_id: str) -> bool {
    return delete_note(note_id);
}

def:pub link_notes_handler(from_note_id: str, to_note_id: str) -> bool {
    return link_notes(from_note_id, to_note_id);
}

def:pub unlink_notes_handler(from_note_id: str, to_note_id: str) -> bool {
    return unlink_notes(from_note_id, to_note_id);
}

def:pub get_related_notes_handler(note_id: str) -> list[NoteData] {
    related = get_related_notes(note_id);
    return [
        NoteData(
            id=jid(n),
            title=n.title,
            content=n.content,
            created_at=n.created_at,
            updated_at=n.updated_at
        )
        for n in related
    ];
}
