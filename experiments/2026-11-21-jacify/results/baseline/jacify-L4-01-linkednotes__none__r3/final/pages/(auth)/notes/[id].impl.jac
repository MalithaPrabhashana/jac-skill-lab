"""Implementation for the single-note page."""

impl NoteDetailPage.load(note_id: str) -> None {
    note = await get_note(note_id);
    rel = await related(note_id, 2);
    insight = None;
    error = "";
}

impl NoteDetailPage.onLink(note_id: str, e: any) -> None {
    e.preventDefault();
    all = await list_notes();
    wanted = target.strip().lower();
    hit: any = None;
    for n in all {
        if n.title.lower() == wanted {
            hit = n;
            break;
        }
    }
    if hit is None {
        error = "No such note";
        return;
    }
    await link_notes(note_id, hit.id);
    target = "";
    await load(note_id);
}

impl NoteDetailPage.onDelete(note_id: str) -> None {
    await delete_note(note_id);
    navigate("/notes");
}

impl NoteDetailPage.onInsight(note_id: str) -> None {
    insight = await note_insight(note_id);
}
