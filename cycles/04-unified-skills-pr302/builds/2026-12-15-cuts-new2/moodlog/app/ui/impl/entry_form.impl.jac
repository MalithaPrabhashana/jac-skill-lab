impl EntryForm(start: EntryView) -> JsxElement {
    has day: str = start.day if start.day != "" else today_iso();
    has mood: int = start.mood;
    has tags: str = ", ".join(start.tags);
    has note: str = start.note;
    has problem: str = "";
    has busy: bool = False;
    has taken: dict[str, str] = {};

    async can with entry {
        try {
            taken = await entry_days();
        } except RemoteError as err {
            problem = problem_text(err);
        }
    }

    clash = day in taken and taken[day] != start.id;

    async def submit(e: any) {
        e.preventDefault();
        problem = day_problem(day) or mood_problem(mood);
        if problem != "" {
            return;
        }
        busy = True;
        try {
            saved: EntryView = await save_entry(start.id, day, mood, split_tags(tags), note);
            busy = False;
            navigate("/entry/" + saved.id);
        } except RemoteError as err {
            problem = problem_text(err);
            busy = False;
        }
    }

    return <form className="card entry-form" onSubmit={submit}>
        <label>Date
            <DatePicker
                value={day}
                onPick={lambda (d: str) { day = d; }}
                marked={taken}
                current={start.id}
            /></label>
        {<p className="hint clash">You already have an entry for {day}. <Link
                to={"/edit/" + taken[day]}
            >Edit that entry</Link> or pick another date.</p>
            if clash
            else None}
        <fieldset className="moods">
            <legend>Mood</legend>
            {[
                <label key={m} className={"mood-pick m" + str(m) + (" on" if mood == m else "")}>
                    <input
                        type="radio"
                        name="mood"
                        value={str(m)}
                        checked={mood == m}
                        onChange={lambda { mood = m; }}
                    />
                    <span className="face">{mood_face(m)}</span>
                    <span>{m} · {mood_label(m)}</span>
                </label>
                for m in [1, 2, 3, 4, 5]
            ]}
        </fieldset>
        <label>Tags
            <input
                name="tags"
                value={tags}
                placeholder="work, walk, family"
                onInput={lambda (e: any) { tags = e.target.value; }}
            /></label>
        <div className="note-edit">
            <label>Note (Markdown)
                <textarea
                    name="note"
                    rows={12}
                    value={note}
                    placeholder="How was the day? **Markdown** works: lists, links, headings."
                    onInput={lambda (e: any) { note = e.target.value; }}
                /></label>
            <div className="preview">
                <span className="preview-label">Preview</span>
                {<Markdown text={note} />
                    if note.strip() != ""
                    else <p className="empty">Nothing to preview yet.</p>}
            </div>
        </div>
        {<p className="error" role="alert">{problem}</p> if problem != "" else None}
        <div className="actions">
            <button type="submit" className="primary" disabled={busy or clash}>
                {"Save changes" if start.id != "" else "Save entry"}
            </button>
        </div>
    </form>;
}
