"""The things Shelfnote keeps, as the windows and the server both see them: shelves, notes and attachments."""

obj Attachment {
    has id: str,
        name: str,
        size: int,
        file: str;
}

obj Note {
    has id: str,
        shelf: str,
        title: str,
        text: str,
        changed: float,
        attachments: list[Attachment] = [];
}

obj Shelf {
    has id: str,
        name: str,
        count: int = 0;
}

obj Overview {
    has shelves: list[Shelf] = [],
        chosen: str = "";
}
