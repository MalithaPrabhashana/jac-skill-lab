"""What crosses between Shelfnote's program and its windows' pages: shelves, notes and attachments as plain values."""

obj Shelf {
    has id: int,
        name: str,
        count: int = 0;
}

obj NoteInfo {
    has id: int,
        shelf_id: int,
        title: str,
        snippet: str,
        changed: float;
}

obj Note {
    has id: int,
        shelf_id: int,
        title: str,
        text: str,
        changed: float;
}

obj Attachment {
    has id: int,
        note_id: int,
        name: str,
        size: int;
}
