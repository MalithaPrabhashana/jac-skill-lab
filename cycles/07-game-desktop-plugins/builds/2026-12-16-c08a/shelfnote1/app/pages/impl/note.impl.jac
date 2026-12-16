impl page(id: str) -> JsxPage {
    has title: str = "";
    has text: str = "";
    has shelf: str = "";
    has changed_at: float = 0.0;
    has shelves: list[Shelf] = [];
    has attachments: list[Attachment] = [];
    has notice: str = "";
    has loaded: bool = False;
    has missing: bool = False;
    has status: str = "";
    has dirty: Ref[bool] = Ref(False);
    has timer: Ref[any] = Ref(None);
    has listener: Ref[any] = Ref(None);

    async def refresh {
        try {
            got = await note(id);
            seen = await overview();
            shelves = seen.shelves;
            if got is None {
                missing = True;
                document.title = "Deleted note";
            } else {
                shelf = got.shelf;
                changed_at = got.changed;
                attachments = got.attachments;
                if not dirty.current {
                    title = got.title;
                    text = got.text;
                    document.title = got.title or "Untitled";
                }
            }
            loaded = True;
        } except RemoteError as e {
            status = f"Could not load: {e}";
        }
    }

    async def save_now {
        clearTimeout(timer.current);
        if not dirty.current or missing {
            return;
        }
        dirty.current = False;
        status = "Saving…";
        try {
            saved = await save_note(id, title, text);
            changed_at = saved.changed;
            status = "";
        } except RemoteError as e {
            dirty.current = True;
            status = f"Not saved: {e}";
        }
    }

    def edited {
        dirty.current = True;
        status = "Editing…";
        clearTimeout(timer.current);
        timer.current = setTimeout(lambda { asyncio.create_task(save_now()); }, 300);
    }

    def typed_title(e: any) {
        title = e.target.value;
        document.title = e.target.value or "Untitled";
        edited();
    }

    def typed_text(e: any) {
        text = e.target.value;
        edited();
    }

    async def moved(e: any) {
        target: str = e.target.value;
        await save_now();
        got = await move_note(id, target);
        shelf = got.shelf;
    }

    async def forget {
        if window.confirm(f"Delete the note “{title or 'Untitled'}”?") {
            dirty.current = False;
            clearTimeout(timer.current);
            await delete_note(id);
        }
    }

    async def open_one(a: Attachment) {
        try {
            await open_attachment(id, a.id);
            notice = "";
        } except RemoteError as e {
            notice = f"Could not open {a.name}: {e}";
        }
    }

    async def remove_one(a: Attachment) {
        if window.confirm(f"Remove the attachment “{a.name}” from this note?") {
            got = await remove_attachment(id, a.id);
            attachments = got.attachments;
            notice = "";
        }
    }

    async can with entry {
        def heard(e: any) {
            what: str = e.detail.what;
            if what == "changed" {
                asyncio.create_task(refresh());
            } elif what == "not-attached" {
                skipped: list[str] = e.detail.value;
                notice = "Only files can be attached, so these were left out: "
                    + ", ".join(skipped);
            } elif what == "flush" {
                asyncio.create_task(save_now());
            }
        }
        listener.current = heard;
        window.addEventListener("webwindow", heard);
        await refresh();
        box: any = document.querySelector(".note-title" if not title else ".note-text");
        box.focus();
    }

    can with exit {
        window.removeEventListener("webwindow", listener.current);
    }

    return <div class="note-window">
        <header class="bar">
            <label class="shelf-pick">
                <span>Shelf</span>
                <select value={shelf} onChange={moved} disabled={missing}>
                    {[<option value={s.id}>{s.name}</option> for s in shelves]}
                </select>
            </label>
            <span class="meta">
                {status or (f"Changed {when(changed_at)}" if changed_at else "")}
            </span>
            <button class="danger" onClick={forget} disabled={missing}>Delete</button>
        </header>
        {<p class="problem">This note was deleted.</p> if missing else None}
        <input
            class="note-title"
            placeholder="Title"
            value={title}
            onInput={typed_title}
            onBlur={lambda { asyncio.create_task(save_now()); }}
            disabled={missing or not loaded}
        />
        <textarea
            class="note-text"
            placeholder="Write your note…"
            value={text}
            onInput={typed_text}
            onBlur={lambda { asyncio.create_task(save_now()); }}
            disabled={missing or not loaded}
        />
        <section class="attachments">
            <header>
                <h2>Attachments</h2>
                <span class="hint-inline">
                    {f"{len(attachments)} file{'s' if len(attachments) != 1 else ''}"
                        if attachments
                        else "Drop files on this window to attach them."}
                </span>
            </header>
            {<p class="problem">{notice}</p> if notice else None}
            <ul class="attachment-list">
                {[
                    <li class="attachment">
                        <button
                            class="open-file"
                            title={f"Open {a.name}"}
                            onClick={lambda { asyncio.create_task(open_one(a)); }}
                        >
                            <span class="file-name">{a.name}</span>
                            <span class="file-size">{size_text(a.size)}</span>
                        </button>
                        <button
                            class="icon danger"
                            title={f"Remove {a.name}"}
                            onClick={lambda { asyncio.create_task(remove_one(a)); }}
                        >
                            ×
                        </button>
                    </li>
                    for a in attachments
                ]}
            </ul>
        </section>
    </div>;
}
