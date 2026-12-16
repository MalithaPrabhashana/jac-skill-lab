impl size_text(size: int) -> str {
    if size < 1024 {
        return f"{size} B";
    }
    kb = size / 1024.0;
    if kb < 1024.0 {
        return f"{kb:.1f} KB" if kb < 10.0 else f"{round(kb)} KB";
    }
    mb = kb / 1024.0;
    if mb < 1024.0 {
        return f"{mb:.1f} MB" if mb < 10.0 else f"{round(mb)} MB";
    }
    return f"{mb / 1024.0:.1f} GB";
}

impl when(t: float) -> str {
    d: any = new(Date, t * 1000.0);
    return str(d.toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}));
}

impl page(id: str) -> JsxPage {
    has note_id: int = int(id);
    has title: str = "";
    has text: str = "";
    has shelf_id: int = 0;
    has changed_at: float = 0.0;
    has shelves: list[Shelf] = [];
    has status: str = "";
    has gone: bool = False;
    has loaded: bool = False;
    has problem: str = "";
    has files: list[Attachment] = [];
    has saving: Ref[bool] = Ref(False);
    has again: Ref[bool] = Ref(False);
    has heard: Ref[any] = Ref(None);
    has title_box: Ref[any] = Ref(None);
    has text_box: Ref[any] = Ref(None);

    async def load {
        got = await read_note(access_key(), note_id);
        shelves = await all_shelves(access_key());
        files = await note_files(access_key(), note_id);
        if got is None {
            gone = True;
            loaded = True;
            return;
        }
        if not loaded {
            title = got.title;
            text = got.text;
            changed_at = got.changed;
        }
        shelf_id = got.shelf_id;
        loaded = True;
    }

    async def flush {
        if saving.current {
            again.current = True;
            return;
        }
        saving.current = True;
        status = "Saving…";
        go = True;
        while go {
            again.current = False;
            got = await save_note(access_key(), note_id, title, text);
            if got is None {
                gone = True;
                go = False;
            } else {
                changed_at = got.changed;
                go = again.current;
            }
        }
        saving.current = False;
        status = "";
    }

    async def settle {
        while saving.current {
            await asyncio.sleep(0.02);
        }
        if loaded and not gone {
            await flush();
        }
        await note_closed(access_key(), note_id);
    }

    def retitled(e: any) {
        title = e.target.value;
        asyncio.create_task(flush());
    }

    def retexted(e: any) {
        text = e.target.value;
        asyncio.create_task(flush());
    }

    def title_keys(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            text_box.current.focus();
        }
    }

    async def move(e: any) {
        target = int(str(e.target.value));
        done = await move_note(access_key(), note_id, target);
        problem = done.problem;
        if done.problem == "" {
            shelf_id = target;
        }
    }

    async def delete_it {
        name = title if title.strip() != "" else "Untitled";
        if not window.confirm(f"Delete the note “{name}”? This cannot be undone.") {
            return;
        }
        await remove_note(access_key(), note_id);
    }

    async def open_it(a: Attachment) {
        done = await open_file(access_key(), a.id);
        problem = done.problem;
    }

    async def remove_it(a: Attachment) {
        if not window.confirm(f"Remove the attachment “{a.name}” from this note?") {
            return;
        }
        done = await remove_file(access_key(), a.id);
        problem = done.problem;
        files = await note_files(access_key(), note_id);
    }

    def told(e: any) {
        what = str(e.detail.what);
        if what == "changed" {
            asyncio.create_task(load());
        } elif what == "attached" {
            problem = str(e.detail.value.problem);
            asyncio.create_task(load());
        } elif what == "closing" {
            asyncio.create_task(settle());
        }
    }

    async can with entry {
        heard.current = told;
        window.addEventListener("webwindow", heard.current);
        await load();
        box = title_box.current if title.strip() == "" else text_box.current;
        if box is not None {
            box.focus();
        }
    }

    can with exit {
        window.removeEventListener("webwindow", heard.current);
    }

    can with [title] entry {
        document.title = title if title.strip() != "" else "Untitled";
    }

    return <div class="sheet">
        {<p class="gone">This note was deleted.</p>
            if gone
            else <>
                <div class="sheet-bar">
                    <span class="status" aria-live="polite">
                        {status
                            if status != ""
                            else ("Changed " + when(changed_at) if changed_at else "")}
                    </span>
                    <label>Shelf <select aria-label="Shelf" value={str(shelf_id)} onChange={move}>
                            {[<option value={str(s.id)}>{s.name}</option> for s in shelves]}
                        </select></label>
                    <button class="quiet danger" onClick={delete_it}>Delete</button>
                </div>
                <p class="problem" role="alert">{problem}</p>
                <input
                    ref={title_box}
                    class="title-field"
                    placeholder="Title"
                    aria-label="Title"
                    value={title}
                    onInput={retitled}
                    onKeyDown={title_keys}
                />
                <textarea
                    ref={text_box}
                    class="text-field"
                    placeholder="Write your note…"
                    aria-label="Text"
                    value={text}
                    onInput={retexted}
                />
                <section class="files" aria-label="Attachments">
                    <h2>{f"Attachments ({len(files)})" if files else "Attachments"}</h2>
                    <ul>
                        {[
                            <li class="file">
                                <span class="name" title={a.name}>{a.name}</span>
                                <span class="size">{size_text(a.size)}</span>
                                <button onClick={lambda { open_it(a) }}>Open</button>
                                <button
                                    class="quiet danger"
                                    aria-label={f"Remove {a.name}"}
                                    onClick={lambda { remove_it(a) }}
                                >Remove</button>
                            </li>
                            for a in files
                        ]}
                    </ul>
                    <p class="hint">Drop files on this window to attach copies of them.</p>
                </section>
            </>}
    </div>;
}
