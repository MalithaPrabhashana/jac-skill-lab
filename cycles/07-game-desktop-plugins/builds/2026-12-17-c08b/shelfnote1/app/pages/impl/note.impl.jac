impl page(id: str) -> JsxPage {
    has title: str = "";
    has text: str = "";
    has shelf_id: int = 0;
    has changed: float = 0.0;
    has shelves: list[Shelf] = [];
    has status: str = "";
    has problem: str = "";
    has loaded: bool = False;
    has missing: bool = False;
    has doomed: bool = False;
    has attachments: list[Attachment] = [];
    has removing: int = 0;
    has notice: str = "";
    has timer: Ref[any] = Ref(None);
    has dirty: Ref[bool] = Ref(False);
    has busy: Ref[bool] = Ref(False);
    has listener: Ref[any] = Ref(None);

    nid = int(id);

    async def save_now {
        if timer.current is not None {
            clearTimeout(timer.current);
            timer.current = None;
        }
        if busy.current or not dirty.current {
            return;
        }
        busy.current = True;
        status = "Saving…";
        failed = False;
        while dirty.current and not failed {
            dirty.current = False;
            try {
                saved = await save_note(nid, title, text);
                changed = saved.changed;
                problem = "";
            } except RemoteError as e {
                dirty.current = True;
                failed = True;
                problem = f"Not saved: {e.detail}";
            }
        }
        busy.current = False;
        status = "" if failed else "Saved";
    }

    async def save_all {
        while busy.current or dirty.current {
            if busy.current {
                await asyncio.sleep(0.05);
            } else {
                await save_now();
                if dirty.current {
                    return;
                }
            }
        }
    }

    def edited {
        dirty.current = True;
        status = "Edited";
        if timer.current is not None {
            clearTimeout(timer.current);
        }
        timer.current = setTimeout(lambda { asyncio.create_task(save_now()); }, SAVE_AFTER_MS);
    }

    async def load_shelves {
        shelves = await list_shelves();
    }

    async def load_attachments {
        try {
            attachments = await list_attachments(nid);
        } except RemoteError as e {
            problem = f"Shelfnote could not list the attachments: {e.detail}";
        }
    }

    async def open_one(attachment_id: int) {
        try {
            await open_attachment(attachment_id);
        } except RemoteError as e {
            problem = f"Could not open it: {e.detail}";
        }
    }

    async def remove_one(attachment_id: int) {
        removing = 0;
        try {
            await remove_attachment(attachment_id);
            notice = "";
        } except RemoteError as e {
            problem = e.detail;
        }
        await load_attachments();
    }

    async def load {
        try {
            found = await get_note(nid);
            if found is None {
                missing = True;
            } else {
                title = found.title;
                text = found.text;
                shelf_id = found.shelf_id;
                changed = found.changed;
            }
            await load_shelves();
            await load_attachments();
        } except RemoteError as e {
            problem = f"Shelfnote could not read this note: {e.detail}";
        }
        loaded = True;
    }

    async def moved(picked: any) {
        target = int(picked.target.value);
        try {
            await save_all();
            note = await move_note(nid, target);
            shelf_id = note.shelf_id;
            changed = note.changed;
        } except RemoteError as e {
            problem = e.detail;
        }
    }

    async def confirm_delete {
        doomed = False;
        if timer.current is not None {
            clearTimeout(timer.current);
            timer.current = None;
        }
        dirty.current = False;
        try {
            await delete_note(nid);
            missing = True;
        } except RemoteError as e {
            problem = e.detail;
        }
    }

    async def heard(e: any) {
        what = e.detail.what;
        if what == "closing" {
            await save_all();
            await note_window_done(nid);
        } elif what == "changed" {
            await load_shelves();
            await load_attachments();
        } elif what == "attaching" {
            count: int = e.detail.value;
            notice = f"Attaching {count} file{'' if count == 1 else 's'}…";
        } elif what == "attached" {
            done: int = e.detail.value.count;
            left_out: list[str] = e.detail.value.left_out;
            notice = f"Attached {done} file{'' if done == 1 else 's'}."
                + (
                    f" Left out {', '.join(left_out)}: only files can be attached."
                        if left_out
                        else ""
                );
            await load_attachments();
        }
    }

    async def title_key(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            document.getElementById("note-text").focus();
        }
    }

    can with [title] entry {
        document.title = title.strip() or "Untitled";
    }

    async can with entry {
        listener.current = heard;
        window.addEventListener("webwindow", heard);
        await load();
    }

    can with exit {
        window.removeEventListener("webwindow", listener.current);
    }

    return <div class="note">
        {<p class="empty">This note was deleted.</p>
            if missing
            else <>
                <header class="note-head">
                    <input
                        id="note-title"
                        class="note-title-field"
                        aria-label="Title"
                        placeholder="Untitled"
                        value={title}
                        disabled={not loaded}
                        onInput={lambda (e: any) {
                            title = e.target.value;
                            edited();
                        }}
                        onKeyDown={title_key}
                        onBlur={save_now}
                    />
                </header>
                <div class="note-bar">
                    <label class="row">
                        <span class="muted">Shelf</span>
                        <select aria-label="Shelf" value={str(shelf_id)} onChange={moved}>
                            {[<option value={str(s.id)}>{s.name}</option> for s in shelves]}
                        </select>
                    </label>
                    <span class="muted note-when">
                        {(status + " · " if status else "")
                            + ("Changed " + when(changed) if changed else "")}
                    </span>
                    {<span class="row confirm-inline">
                            Delete this note?
                            <button class="danger" onClick={confirm_delete}>Delete</button><button
                            onClick={lambda { doomed = False; }}
                        >Cancel</button></span>
                        if doomed
                        else <button
                            class="link danger"
                            onClick={lambda { doomed = True; }}
                        >Delete note</button>}
                </div>
                {<p class="problem" role="alert">{problem}</p> if problem else None}
                <textarea
                    id="note-text"
                    class="note-text"
                    aria-label="Text"
                    placeholder="Write here"
                    value={text}
                    disabled={not loaded}
                    onInput={lambda (e: any) {
                        text = e.target.value;
                        edited();
                    }}
                    onBlur={save_now}
                />
                <section class="attachments" aria-label="Attachments">
                    <h3>
                        Attachments{f" ({len(attachments)})" if attachments else ""}<span
                            class="muted drop-hint"
                        >Drop files on this window to attach them</span></h3>
                    {<p class="notice" role="status">{notice}</p> if notice else None}
                    <ul class="attachment-list">
                        {[
                            <li class="attachment">
                                <span class="attachment-name" title={a.name}>{a.name}</span>
                                <span class="muted attachment-size">{size_label(a.size)}</span>
                                {<span class="row">
                                    <button
                                        class="danger"
                                        onClick={lambda { remove_one(a.id) }}
                                    >Remove</button>
                                    <button onClick={lambda { removing = 0; }}>Keep</button>
                                </span>
                                    if removing == a.id
                                    else <span class="row">
                                        <button
                                            class="link"
                                            onClick={lambda { open_one(a.id) }}
                                        >Open</button>
                                        <button
                                            class="link danger"
                                            onClick={lambda { removing = a.id; }}
                                        >Remove</button>
                                    </span>}
                            </li>
                            for a in attachments
                        ]}
                    </ul>
                </section>
            </>}
    </div>;
}
