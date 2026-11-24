impl NotePage.load -> None {
    note = await get_note(id);
    rel = await related(id, 2);
    insight = None;
    error = "";
}

impl NotePage.onLink(e: FormEvent) -> None {
    e.preventDefault();
    all: list[NoteSummary] = [];
    all = await list_notes();
    hit: NoteSummary | None = None;
    for n in all {
        if n.title.lower() == target.strip().lower() {
            hit = n;
        }
    }
    if hit is None {
        error = "No such note";
        return;
    }
    await link(id, hit.id);
    target = "";
    await load();
}

impl NotePage.onGetInsight -> None {
    insight = await note_insight(id);
}

impl NotePage.onDelete -> None {
    await delete_note(id);
    nav("/notes");
}
