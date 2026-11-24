impl NotesPage.refresh -> None {
    notes = await list_notes();
}

impl NotesPage.onAdd(e: FormEvent) -> None {
    e.preventDefault();
    made: NoteSummary | None = None;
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

impl NotesPage.onAsk(e: FormEvent) -> None {
    e.preventDefault();
    answer = await ask(question);
}
