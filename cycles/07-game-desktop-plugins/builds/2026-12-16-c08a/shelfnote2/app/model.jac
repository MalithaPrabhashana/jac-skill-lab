"""What Shelfnote keeps, as the store and the windows both see it: shelves, notes and attachments."""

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
        size: int;
}
