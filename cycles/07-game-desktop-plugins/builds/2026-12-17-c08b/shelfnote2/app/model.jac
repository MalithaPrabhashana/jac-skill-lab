"""What Shelfnote's server and its pages both speak of: shelves, notes, attachments and what a change came to."""

obj Shelf {
    has id: int,
        name: str,
        count: int = 0;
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
        size: int,
        path: str;
}

obj Done {
    has id: int = 0,
        problem: str = "";
}
