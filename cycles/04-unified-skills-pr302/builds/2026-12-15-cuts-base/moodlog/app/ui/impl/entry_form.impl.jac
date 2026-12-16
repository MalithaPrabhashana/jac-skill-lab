impl EntryForm(start: EntryView) -> JsxElement {
    has day: str = start.date;
    has mood: int = start.mood;
    has tag_text: str = " ".join(start.tags);
    has note: str = start.note;
    has problem: str = "";
    has saving: bool = False;
    has taken: list[str] = [];

    editing = start.id != "";

    async can with entry {
        try {
            got: list[str] = await entry_dates();
            taken = got;
        } except RemoteError {
            taken = [];
        }
    }

    async def save(e: any) {
        e.preventDefault();
        if saving {
            return;
        }
        if day == "" {
            problem = "Pick a date for the entry.";
            return;
        }
        if mood < 1 {
            problem = "Choose a mood from 1 to 5.";
            return;
        }
        problem = "";
        saving = True;
        try {
            tags = split_tags(tag_text);
            kept: EntryView = await update_entry(start.id, day, mood, tags, note)
                if start.id != ""
                else await add_entry(day, mood, tags, note);
            navigate(f"/entry/{kept.id}");
        } except RemoteError as err {
            problem = err.detail;
        }
        saving = False;
    }

    return <form className="entry-form" onSubmit={save}>
        <DateField value={day} marked={taken} onPick={lambda (d: str) { day = d; }} />
        <div className="field">
            <span className="label">Mood</span>
            <MoodPicker value={mood} onPick={lambda (m: int) { mood = m; }} />
        </div>
        <label className="field">
            <span className="label">Tags</span>
            <input
                name="tags"
                value={tag_text}
                placeholder="work sleep family (space or comma separated)"
                onInput={lambda (e: any) { tag_text = e.target.value; }}
            />
            <TagChips tags={split_tags(tag_text)} />
        </label>
        <div className="field">
            <label className="label" htmlFor="note-text">Note <small>(Markdown)</small></label>
            <div className="editor">
                <textarea
                    id="note-text"
                    name="note"
                    rows={10}
                    value={note}
                    placeholder="How was today? **Markdown** works: lists, *emphasis*, links…"
                    onInput={lambda (e: any) { note = e.target.value; }}
                />
                <div className="preview" aria-live="polite">
                    <div className="preview-label">Preview</div>
                    <NoteView text={note} empty="Nothing to preview yet." />
                </div>
            </div>
        </div>
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        <div className="actions">
            <button type="submit" className="primary" disabled={saving}>
                {"Saving…" if saving else ("Save changes" if editing else "Add entry")}
            </button>
            <button type="button" onClick={lambda { navigate("/"); }}>Cancel</button>
        </div>
    </form>;
}
