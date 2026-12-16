impl page(id: str) -> JsxPage {
    has title: str = "";
    has text: str = "";
    has saved_title: str = "";
    has saved_text: str = "";
    has shelf_id: int = 0;
    has changed_at: float = 0.0;
    has shelves: list[Shelf] = [];
    has status: str = "";
    has loaded: bool = False;
    has gone: bool = False;
    has files: list[Attachment] = [];
    has notice: str = "";
    has timer: Ref[any] = Ref(None);
    has listener: Ref[any] = Ref(None);
    has busy: Ref[bool] = Ref(False);
    has again: Ref[bool] = Ref(False);

    k = window_key();
    nid = int(id);
    dirty = title != saved_title or text != saved_text;
    shown_status = "Not saved yet"
        if dirty and not status
        else (status or (f"Changed {when(changed_at)}" if loaded else ""));

    async def load(first: bool) {
        try {
            n = await read_note(k, nid);
            got = await list_shelves(k);
            shelves = got;
            files = await note_files(k, nid);
            shelf_id = n.shelf_id;
            changed_at = n.changed;
            if first or (title == saved_title and text == saved_text) {
                title = n.title;
                text = n.text;
                saved_title = n.title;
                saved_text = n.text;
            }
            loaded = True;
        } except Exception as e {
            if loaded or first {
                gone = True;
                status = failure(e);
            }
        }
    }

    async def save {
        if busy.current {
            again.current = True;
            return;
        }
        if title == saved_title and text == saved_text {
            return;
        }
        busy.current = True;
        t = title;
        x = text;
        status = "Saving…";
        try {
            n = await save_note(k, nid, t, x);
            saved_title = t;
            saved_text = x;
            changed_at = n.changed;
            status = "";
        } except Exception as e {
            status = "Not saved: " + failure(e);
        }
        busy.current = False;
        if again.current {
            again.current = False;
            await save();
        }
    }

    def save_soon {
        if timer.current is not None {
            clearTimeout(timer.current);
        }
        timer.current = setTimeout(lambda { asyncio.create_task(save()); }, 500);
    }

    async def finish {
        if timer.current is not None {
            clearTimeout(timer.current);
        }
        await save();
        try {
            await closed_note(k, nid);
        } except Exception as e {
            status = failure(e);
        }
    }

    async def move_to(ev: any) {
        target = int(ev.target.value);
        try {
            n = await move_note(k, nid, target);
            shelf_id = n.shelf_id;
            changed_at = n.changed;
        } except Exception as e {
            status = failure(e);
        }
    }

    async def drop {
        if not window.confirm(f"Delete the note “{untitled(title)}”?") {
            return;
        }
        if timer.current is not None {
            clearTimeout(timer.current);
        }
        try {
            await remove_note(k, nid);
        } except Exception as e {
            status = failure(e);
        }
    }

    async def show_file(a: Attachment) {
        try {
            await open_file(k, a.id);
            notice = "";
        } except Exception as e {
            notice = failure(e);
        }
    }

    async def drop_file(a: Attachment) {
        if not window.confirm(f"Remove the attachment “{a.name}” from this note?") {
            return;
        }
        try {
            await remove_file(k, a.id);
            notice = "";
        } except Exception as e {
            notice = failure(e);
        }
        await load(False);
    }

    def attached(value: any) {
        added = int(value.added);
        refused: list[str] = value.refused;
        said = f"Attached {added} file{'' if added == 1 else 's'}." if added else "";
        if refused {
            said = (said + " " if said else "")
                + "Not attached, as they are not files: "
                + ", ".join(refused)
                + ".";
        }
        notice = said;
    }

    def heard(what: str, value: any) {
        if what == "changed" {
            asyncio.create_task(load(False));
        } elif what == "closing" {
            asyncio.create_task(finish());
        } elif what == "attached" {
            attached(value);
            asyncio.create_task(load(False));
        }
    }

    async can with entry {
        listener.current = hear(heard);
        await load(True);
    }

    can with exit {
        unhear(listener.current);
    }

    return <div class="note">
        {<div class="gone" role="alert">
            <p>This note is no longer here.</p>
            <p class="muted">{status}</p>
        </div>
            if gone
            else <>
                <div class="note-bar">
                    <label class="shelf-pick">
                        <span>Shelf</span>
                        <select value={str(shelf_id)} onChange={move_to} aria-label="Shelf">
                            {[<option value={str(s.id)}>{s.name}</option> for s in shelves]}
                        </select>
                    </label>
                    <span class="status" aria-live="polite">{shown_status}</span>
                    <button class="danger" onClick={drop}>Delete</button>
                </div>
                <input
                    class="note-title-field"
                    value={title}
                    placeholder="Title"
                    aria-label="Title"
                    onInput={lambda (e: any) {
                        title = str(e.target.value);
                        save_soon();
                    }}
                    onBlur={lambda { asyncio.create_task(save()); }}
                />
                <textarea
                    class="note-text"
                    value={text}
                    placeholder="Write your note…"
                    aria-label="Text"
                    onInput={lambda (e: any) {
                        text = str(e.target.value);
                        save_soon();
                    }}
                    onBlur={lambda { asyncio.create_task(save()); }}
                ></textarea>
                <section class="files" aria-label="Attachments">
                    <div class="files-head">
                        <h2>Attachments{f" ({len(files)})" if files else ""}</h2>
                        <span class="muted">Drop files on this window to attach them</span>
                    </div>
                    {<p class="notice" role="status">{notice}</p> if notice else None}
                    <ul class="file-list">
                        {[
                            <li class="file">
                                <span class="file-name" title={a.name}>{a.name}</span>
                                <span class="file-size">{size_text(a.size)}</span>
                                <button
                                    onClick={lambda { asyncio.create_task(show_file(a)); }}
                                    aria-label={"Open " + a.name}
                                >Open</button>
                                <button
                                    class="danger"
                                    onClick={lambda { asyncio.create_task(drop_file(a)); }}
                                    aria-label={"Remove " + a.name}
                                >Remove</button>
                            </li>
                            for a in files
                        ]}
                    </ul>
                </section>
            </>}
    </div>;
}
