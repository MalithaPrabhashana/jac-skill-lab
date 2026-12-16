impl page -> JsxPage {
    has shelves: list[Shelf] = [];
    has chosen: str = "";
    has notes: list[Note] = [];
    has query: str = "";
    has results: list[Note] = [];
    has renaming: str = "";
    has draft: str = "";
    has problem: str = "";
    has search_box: Ref[any] = Ref(None);
    has listener: Ref[any] = Ref(None);
    has timer: Ref[any] = Ref(None);

    searching = query.strip() != "";
    showing = results if searching else notes;
    names = {s.id: s.name for s in shelves};
    counts = {s.id: s.count for s in shelves};
    shelf_ids = [s.id for s in shelves];
    current = names.get(chosen, "");

    async def reload {
        try {
            seen = await overview();
            shelves = seen.shelves;
            chosen = seen.chosen;
            notes = await notes_on(chosen) if chosen else [];
            if query.strip() {
                results = await search_notes(query);
            }
            problem = "";
        } except RemoteError as e {
            problem = f"Shelfnote could not load: {e}";
        }
    }

    async def pick(shelf_id: str) {
        query = "";
        results = [];
        chosen = shelf_id;
        await choose_shelf(shelf_id);
        notes = await notes_on(shelf_id);
    }

    async def run_search {
        results = await search_notes(query) if query.strip() else [];
    }

    def typed(e: any) {
        query = e.target.value;
        clearTimeout(timer.current);
        timer.current = setTimeout(lambda { asyncio.create_task(run_search()); }, 120);
    }

    def begin_rename(shelf_id: str) {
        renaming = shelf_id;
        draft = names.get(shelf_id, "");
        setTimeout(
            lambda {
                box: any = document.querySelector(".rename");
                if box is not JsNull {
                    box.focus();
                    box.select();
                }
            },
            0,
        );
    }

    async def finish_rename {
        target = renaming;
        if not target {
            return;
        }
        renaming = "";
        if draft.strip() and draft.strip() != names.get(target, "") {
            await rename_shelf(target, draft);
        }
        await reload();
    }

    async def rename_keys(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            await finish_rename();
        } elif e.key == "Escape" {
            renaming = "";
        }
    }

    async def new_shelf {
        made = await add_shelf("New Shelf");
        await reload();
        begin_rename(made.id);
    }

    async def drop_shelf {
        if not chosen {
            return;
        }
        count = 0;
        for s in shelves {
            if s.id == chosen {
                count = s.count;
            }
        }
        asked = f"Delete the shelf “{current}”?";
        if count {
            asked = f"Delete the shelf “{current}” and its {count} note{'s' if count != 1 else ''}?";
        }
        if window.confirm(asked) {
            await delete_shelf(chosen);
            await reload();
        }
    }

    async def new_note {
        if not chosen {
            made = await add_shelf("Notes");
            chosen = made.id;
        }
        await add_note(chosen);
        await reload();
    }

    async def forget(note: Note) {
        name = note.title or "Untitled";
        if window.confirm(f"Delete the note “{name}”?") {
            await delete_note(note.id);
            await reload();
        }
    }

    def dragged(e: any, note_id: str) {
        e.dataTransfer.setData("text/x-shelfnote", note_id);
        e.dataTransfer.effectAllowed = "move";
    }

    def over(e: any) {
        e.preventDefault();
        e.dataTransfer.dropEffect = "move";
    }

    async def dropped_on(e: any, shelf_id: str) {
        e.preventDefault();
        note_id: str = e.dataTransfer.getData("text/x-shelfnote");
        if note_id {
            await move_note(note_id, shelf_id);
            await reload();
        }
    }

    def focus_search {
        box: any = search_box.current;
        if box is not None and box is not JsNull {
            box.focus();
            box.select();
        }
    }

    async def rename_new(shelf_id: str) {
        await reload();
        begin_rename(shelf_id);
    }

    async can with entry {
        def heard(e: any) {
            what: str = e.detail.what;
            if what == "changed" {
                asyncio.create_task(reload());
            } elif what == "find" {
                focus_search();
            } elif what == "drop-hint" {
                problem = "To attach files, open a note and drop them on its window.";
            } elif what == "rename-shelf" {
                asyncio.create_task(rename_new(str(e.detail.value)));
            }
        }
        listener.current = heard;
        window.addEventListener("webwindow", heard);
        await reload();
        asked: any = new(URLSearchParams, window.location.search);
        if asked.has("find") {
            focus_search();
        }
        if asked.has("rename") {
            begin_rename(str(asked.get("rename")));
        }
    }

    can with exit {
        window.removeEventListener("webwindow", listener.current);
    }

    return <div class="main">
        <aside class="shelves">
            <header class="bar">
                <h1>Shelves</h1>
                <button class="icon" title="New Shelf" onClick={new_shelf}>+</button>
            </header>
            <ul class="shelf-list">
                {[
                    <li
                        class={"shelf chosen" if sid == chosen and not searching else "shelf"}
                        onClick={lambda { asyncio.create_task(pick(sid)); }}
                        onDblClick={lambda { begin_rename(sid); }}
                        onDragOver={over}
                        onDrop={lambda (e: any) { asyncio.create_task(dropped_on(e, sid)); }}
                    >
                        {<input
                            class="rename"
                            value={draft}
                            onInput={lambda (e: any) { draft = e.target.value; }}
                            onKeyDown={rename_keys}
                            onBlur={lambda { asyncio.create_task(finish_rename()); }}
                        />
                            if renaming == sid
                            else <span class="name">{names.get(sid, "")}</span>}
                        <span class="count">{counts.get(sid, 0)}</span>
                    </li>
                    for sid in shelf_ids
                ]}
            </ul>
            {<p class="hint">No shelves yet. Make one with +.</p> if not shelves else None}
            <footer class="bar">
                <button disabled={not chosen} onClick={lambda { begin_rename(chosen); }}>
                    Rename
                </button>
                <button disabled={not chosen} onClick={drop_shelf}>Delete</button>
            </footer>
        </aside>
        <section class="notes">
            <header class="bar">
                <input
                    class="search"
                    type="search"
                    placeholder="Search notes"
                    ref={search_box}
                    value={query}
                    onInput={typed}
                />
                <button class="primary" onClick={new_note}>New Note</button>
            </header>
            <h2 class="heading">
                {f"Notes with “{query.strip()}”" if searching else current or "No shelf chosen"}
            </h2>
            {<p class="problem">{problem}</p> if problem else None}
            <ul class="note-list">
                {[
                    <li
                        class="note"
                        draggable="true"
                        onDragStart={lambda (e: any) { dragged(e, n.id); }}
                    >
                        <button
                            class="open"
                            onClick={lambda { asyncio.create_task(open_note(n.id)); }}
                        >
                            <span class="title">{n.title or "Untitled"}</span>
                            <span class="snippet">{n.text[:140]}</span>
                            <span class="meta">
                                {when(n.changed)}
                                {f" · {names.get(n.shelf, '')}" if searching else ""}
                                {f" · {len(n.attachments)} attached" if n.attachments else ""}
                            </span>
                        </button>
                        <button
                            class="icon danger"
                            title="Delete note"
                            onClick={lambda { asyncio.create_task(forget(n)); }}
                        >
                            ×
                        </button>
                    </li>
                    for n in showing
                ]}
            </ul>
            {<p class="hint">{"No notes match." if searching else "No notes on this shelf yet."}</p>
                if not showing and (searching or chosen)
                else None}
        </section>
    </div>;
}
