"""Implementation for the notes list page."""

impl NotesIndexPage.refresh -> None {
    notes = await list_notes();
}

impl NotesIndexPage.onAdd(e: any) -> None {
    e.preventDefault();
    made = await add_note(title, body);
    if made is None {
        error = "Could not add note";
        return;
    }
    error = "";
    title = "";
    body = "";
    await refresh();
}

impl NotesIndexPage.onAsk(e: any) -> None {
    e.preventDefault();
    result = await ask(question);
    answer = result or "";
}
