impl NotesIndex.loadNotes -> None {
    notes = await list_notes();
    loaded = True;
}

impl NotesIndex.handleCreate(e: any) -> None {
    e.preventDefault();
    clean = title.strip();
    if not clean {
        return;
    }
    creating = True;
    _ = await create_note(clean, "");
    title = "";
    notes = await list_notes();
    creating = False;
}
