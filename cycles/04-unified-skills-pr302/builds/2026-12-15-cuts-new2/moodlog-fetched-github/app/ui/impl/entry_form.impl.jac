impl split_tags(text: str) -> list[str] {
    parts: list[str] = [];
    for piece in text.replace("\n", ",").split(",") {
        word = piece.strip().lstrip("#").strip().lower();
        if word != "" and word not in parts {
            parts.append(word);
        }
    }
    return parts;
}

impl draft_key(who: str, start: EntryView | None) -> str {
    return f"moodlog:draft:{who}:" + (start.id if start is not None else "new");
}

impl EntryForm(start: EntryView | None = None) -> JsxElement {
    has day: str = start.day if start is not None else today_text();
    has mood: int = start.mood if start is not None else 0;
    has tags_text: str = ", ".join(start.tags) if start is not None else "";
    has note: str = start.note if start is not None else "";
    has who: str = "";
    has known_tags: list[str] = [];
    has days: list[DayMood] = [];
    has restored: bool = False;
    has saving: bool = False;
    has problem: str = "";

    first_day = start.day if start is not None else "";
    first_mood = start.mood if start is not None else 0;
    first_tags = ", ".join(start.tags) if start is not None else "";
    first_note = start.note if start is not None else "";
    chosen = split_tags(tags_text);
    editing = start is not None;
    clash = [d for d in days if d.day == day and (start is None or d.id != start.id)];

    async can with entry {
        me = await signed_in_as();
        saved = localStorage.getItem(draft_key(me, start));
        if saved is not None and saved is not JsNull {
            try {
                d: dict[str, any] = JSON.parse(saved);
                day = str(d["day"]);
                mood = int(d["mood"]);
                tags_text = str(d["tags"]);
                note = str(d["note"]);
                restored = True;
            } except Exception {
                localStorage.removeItem(draft_key(me, start));
            }
        }
        who = me;
        try {
            known_tags = await all_tags();
            days = await entry_days();
        } except RemoteError {
            known_tags = [];
        }
    }

    can with [who, day, mood, tags_text, note] entry {
        if who != "" {
            key = draft_key(who, start);
            same = (
                (day == first_day or (not editing and day == today_text()))
                and mood == first_mood
                and tags_text == first_tags
                and note == first_note
            );
            if same {
                localStorage.removeItem(key);
            } else {
                localStorage.setItem(
                    key, JSON.stringify({"day": day, "mood": mood, "tags": tags_text, "note": note})
                );
            }
        }
    }

    def add_tag(t: str) {
        if t not in chosen {
            tags_text = ", ".join(chosen + [t]);
        }
    }

    def discard {
        localStorage.removeItem(draft_key(who, start));
        day = start.day if start is not None else today_text();
        mood = first_mood;
        tags_text = first_tags;
        note = first_note;
        restored = False;
        problem = "";
    }

    def cancel {
        localStorage.removeItem(draft_key(who, start));
        navigate(f"/entry/{start.id}" if start is not None else "/");
    }

    async def save(e: any) {
        e.preventDefault();
        if saving {
            return;
        }
        if mood < 1 {
            problem = "Choose a mood from 1 to 5.";
            return;
        }
        if day.strip() == "" {
            problem = "Pick a date for the entry.";
            return;
        }
        saving = True;
        problem = "";
        try {
            if start is not None {
                kept: EntryView = await update_entry(start.id, day, mood, chosen, note);
            } else {
                kept = await add_entry(day, mood, chosen, note);
            }
            localStorage.removeItem(draft_key(who, start));
            saving = False;
            navigate(f"/entry/{kept.id}");
        } except RemoteError as err {
            problem = err.detail;
            saving = False;
        }
    }

    return <form className="entry-form" onSubmit={save} noValidate={True}>
        {<div className="notice" role="status">
                Restored your unsaved changes from last time.
                <button type="button" className="link" onClick={discard}>Discard them</button></div>
            if restored
            else None}
        <div className="field">
            <label htmlFor="entry-day">Date</label>
            <DateField
                id="entry-day"
                value={day}
                onPick={lambda (picked: str) { day = picked; }}
                days={days}
            />
            {<p className="clash" role="status">
                    You already have an entry for this day.{" "}<Link
                    to={f"/entry/{clash[0].id}"}
                >Open it</Link> to change it, or pick another date.
                </p>
                if len(clash) > 0
                else None}
        </div>
        <fieldset className="field mood-picker">
            <legend>Mood</legend>
            <div className="moods" role="radiogroup" aria-label="Mood from 1 to 5">
                {[
                    <button
                        key={m}
                        type="button"
                        role="radio"
                        aria-checked={mood == m}
                        className={"mood-choice" + (" chosen" if mood == m else "")}
                        style={{"--mood": mood_color(m)}}
                        onClick={lambda { mood = m; }}
                    >
                        <span className="face" aria-hidden="true">{mood_face(m)}</span>
                        <span className="num">{m}</span>
                        <span className="name">{mood_name(m)}</span>
                    </button>
                    for m in [1, 2, 3, 4, 5]
                ]}
            </div>
        </fieldset>
        <div className="field">
            <label htmlFor="entry-tags">Tags <span
                    className="hint"
                >separate with commas</span></label>
            <input
                id="entry-tags"
                type="text"
                value={tags_text}
                placeholder="work, family, running"
                autoComplete="off"
                onInput={lambda (e: any) { tags_text = e.target.value; }}
            />
            {<div className="tags suggestions">
                <span className="hint">Your tags:</span>
                {[
                    <TagChip key={t} tag={t} onPick={add_tag} />
                    for t in known_tags
                    if t not in chosen
                ]}
            </div>
                if len([t for t in known_tags if t not in chosen]) > 0
                else None}
        </div>
        <div className="field">
            <label htmlFor="entry-note">Note <span
                    className="hint"
                >Markdown: **bold**, _italic_, - lists, # headings, [links](https://…)</span></label>
            <div className="note-editor">
                <textarea
                    id="entry-note"
                    rows={12}
                    value={note}
                    placeholder="How was the day?"
                    onInput={lambda (e: any) { note = e.target.value; }}
                />
                <section
                    className="preview"
                    aria-label="Live preview of the note"
                    aria-live="polite"
                >
                    <div className="preview-label">Preview</div>
                    {<Markdown text={note} />
                        if note.strip() != ""
                        else <p
                            className="muted"
                        >Nothing to preview yet. Start writing and the formatted note appears here.</p>}
                </section>
            </div>
        </div>
        {<p className="problem" role="alert">{problem}</p> if problem != "" else None}
        <div className="actions">
            <button type="submit" className="primary" disabled={saving}>
                {"Saving…" if saving else ("Save changes" if editing else "Save entry")}
            </button>
            <button type="button" className="ghost" onClick={cancel}>Cancel</button>
        </div>
    </form>;
}
