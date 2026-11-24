node Note {
    has title: str,
        content: str,
        created_at: int,
        updated_at: int;
}

edge NoteLink: Note --> Note {
    has description: str = "";
}
