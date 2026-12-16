impl page -> JsxPage {
    has shelves: list[Shelf] = [];
    has chosen: int = 0;
    has listed: list[Note] = [];
    has query: str = "";
    has naming: int = 0;
    has draft: str = "";
    has problem: str = "";
    has loaded: bool = False;
    has finder: Ref[any] = Ref(None);
    has namer: Ref[any] = Ref(None);
    has listener: Ref[any] = Ref(None);
    has asked: Ref[int] = Ref(0);

    k = window_key();
    searching = query.strip() != "";
    picked = [s for s in shelves if s.id == chosen];
    heading = f"Found for “{query.strip()}”"
        if searching
        else (picked[0].name if picked else "No shelf");

    def shelf_name(id: int) -> str {
        for s in shelves {
            if s.id == id {
                return s.name;
            }
        }
        return "";
    }

    async def refresh_notes {
        ticket = (asked.current or 0) + 1;
        asked.current = ticket;
        words = query.strip();
        found: list[Note] = [];
        try {
            if words {
                found = await find_notes(k, words);
            } elif chosen {
                found = await shelf_notes(k, chosen);
            }
        } except Exception as e {
            problem = failure(e);
        }
        if ticket == asked.current {
            listed = found;
        }
    }

    async def refresh {
        try {
            got = await list_shelves(k);
            pick = chosen;
            if pick == 0 {
                pick = await chosen_shelf(k);
            }
            if not any([s.id == pick for s in got]) {
                pick = got[0].id if got else 0;
            }
            shelves = got;
            chosen = pick;
            loaded = True;
        } except Exception as e {
            problem = failure(e);
        }
        await refresh_notes();
    }

    async def pick_shelf(id: int) {
        chosen = id;
        query = "";
        problem = "";
        await refresh_notes();
        try {
            await choose_shelf(k, id);
        } except Exception as e {
            problem = failure(e);
        }
    }

    def start_naming(id: int, name: str) {
        naming = id;
        draft = name;
        problem = "";
        later_focus(namer);
    }

    async def finish_naming {
        try {
            if naming == -1 {
                made = await make_shelf(k, draft);
                chosen = made.id;
                query = "";
            } elif naming > 0 {
                await rename_shelf(k, naming, draft);
            }
            naming = 0;
            problem = "";
        } except Exception as e {
            problem = failure(e);
            later_focus(namer);
            return;
        }
        await refresh();
    }

    async def naming_key(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            await finish_naming();
        } elif e.key == "Escape" {
            e.preventDefault();
            naming = 0;
            problem = "";
        }
    }

    async def drop_shelf {
        gone = [s for s in shelves if s.id == chosen];
        if not gone {
            return;
        }
        s = gone[0];
        held = f" and its {s.count} note{'' if s.count == 1 else 's'}" if s.count else "";
        if not window.confirm(f"Delete the shelf “{s.name}”{held}?") {
            return;
        }
        try {
            await remove_shelf(k, s.id);
            chosen = 0;
            await choose_shelf(k, 0);
        } except Exception as e {
            problem = failure(e);
        }
        await refresh();
    }

    async def new_note {
        try {
            await make_note(k, chosen);
            query = "";
        } except Exception as e {
            problem = failure(e);
        }
        await refresh();
    }

    async def drop_note(n: Note) {
        if not window.confirm(f"Delete the note “{untitled(n.title)}”?") {
            return;
        }
        try {
            await remove_note(k, n.id);
        } except Exception as e {
            problem = failure(e);
        }
        await refresh();
    }

    async def open_one(n: Note) {
        try {
            await open_note(k, n.id);
        } except Exception as e {
            problem = failure(e);
            await refresh();
        }
    }

    def search_for(e: any) {
        query = str(e.target.value);
        asyncio.create_task(refresh_notes());
    }

    def search_key(e: any) {
        if e.key == "Escape" and query {
            e.preventDefault();
            query = "";
            asyncio.create_task(refresh_notes());
        }
    }

    def heard(what: str, value: any) {
        if what == "changed" {
            asyncio.create_task(refresh());
        } elif what == "find" {
            later_focus(finder);
        } elif what == "new-shelf" {
            start_naming(-1, "");
        } elif what == "dropped-here" {
            problem = "To attach files, open a note and drop them onto its window.";
        }
    }

    async can with entry {
        listener.current = hear(heard);
        await refresh();
        asked_for = window_intent();
        if asked_for {
            heard(asked_for, None);
        }
    }

    can with exit {
        unhear(listener.current);
    }

    return <div class="main">
        <aside class="side" aria-label="Shelves">
            <div class="side-head">
                <h2>Shelves</h2>
                <button
                    class="icon"
                    title="New Shelf"
                    aria-label="New shelf"
                    onClick={lambda { start_naming(-1, ""); }}
                >+</button>
            </div>
            <ul class="shelf-list">
                {[
                    <li>
                        {<input
                            class="name-field"
                            ref={namer}
                            value={draft}
                            maxlength="80"
                            aria-label="Shelf name"
                            onInput={lambda (e: any) { draft = str(e.target.value); }}
                            onKeyDown={naming_key}
                            onBlur={lambda { naming = 0 if naming == s.id else naming; }}
                        />
                            if naming == s.id
                            else <button
                                class={"shelf" + (" picked" if s.id == chosen and not searching else "")}
                                onClick={lambda { asyncio.create_task(pick_shelf(s.id)); }}
                                onDblClick={lambda { start_naming(s.id, s.name); }}
                                title="Double-click to rename"
                            >
                                <span class="shelf-name">{s.name}</span>
                                <span class="count">{s.count}</span>
                            </button>}
                    </li>
                    for s in shelves
                ]}
                {<li>
                    <input
                        class="name-field"
                        ref={namer}
                        value={draft}
                        maxlength="80"
                        placeholder="New shelf name"
                        aria-label="New shelf name"
                        onInput={lambda (e: any) { draft = str(e.target.value); }}
                        onKeyDown={naming_key}
                        onBlur={lambda { naming = 0 if naming == -1 and draft.strip() == "" else naming; }}
                    />
                </li>
                    if naming == -1
                    else None}
            </ul>
            {<p class="side-empty">No shelves yet. Make one with + above.</p>
                if loaded and not shelves and naming != -1
                else None}
            <div class="side-foot">
                <button
                    disabled={not picked or searching}
                    onClick={lambda { start_naming(chosen, picked[0].name if picked else ""); }}
                >Rename</button>
                <button
                    class="danger"
                    disabled={not picked or searching}
                    onClick={drop_shelf}
                >Delete</button>
            </div>
        </aside>
        <section class="body">
            <div class="toolbar">
                <input
                    class="search"
                    type="search"
                    ref={finder}
                    value={query}
                    placeholder="Search all notes"
                    aria-label="Search notes"
                    onInput={search_for}
                    onKeyDown={search_key}
                />
                <button class="primary" onClick={new_note}>New Note</button>
            </div>
            <h1 class="list-title">{heading}</h1>
            {<p class="problem" role="alert">{problem}</p> if problem else None}
            {<p class="empty">
                {"No note has those words."
                    if searching
                    else (
                        "This shelf has no notes yet."
                            if shelves
                            else "Make a shelf, then add notes to it."
                    )}
            </p>
                if loaded and not listed
                else None}
            <ul class="note-list">
                {[
                    <li class="note-item">
                        <button
                            class="note-row"
                            title="Open this note"
                            onClick={lambda { asyncio.create_task(open_one(n)); }}
                        >
                            <span class="note-title">{untitled(n.title)}</span>
                            <span class="note-snippet">{first_line(n.text)}</span>
                            <span class="note-meta">
                                {(shelf_name(n.shelf_id) + " · " if searching else "")
                                    + when(n.changed)}
                            </span>
                        </button>
                        <button
                            class="row-delete"
                            title="Delete this note"
                            aria-label={"Delete " + untitled(n.title)}
                            onClick={lambda { asyncio.create_task(drop_note(n)); }}
                        >×</button>
                    </li>
                    for n in listed
                ]}
            </ul>
        </section>
    </div>;
}
