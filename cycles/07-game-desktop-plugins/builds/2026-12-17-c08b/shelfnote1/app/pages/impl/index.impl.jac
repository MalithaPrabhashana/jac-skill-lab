impl focus_field(id: str) {
    def focusing {
        el: any = document.getElementById(id);
        if el is not None and el is not JsNull {
            el.focus();
            el.select();
        }
    }
    setTimeout(focusing, 0);
}

impl page -> JsxPage {
    has shelves: list[Shelf] = [];
    has chosen: int = 0;
    has notes: list[NoteInfo] = [];
    has query: str = "";
    has editing: int = 0;
    has draft: str = "";
    has doomed: bool = False;
    has problem: str = "";
    has loaded: bool = False;
    has asked: Ref[int] = Ref(0);
    has listener: Ref[any] = Ref(None);

    picked = [s for s in shelves if s.id == chosen];
    shelf_name = picked[0].name if picked else "";
    shelf_count = picked[0].count if picked else 0;
    names = {s.id: s.name for s in shelves};
    searching = query.strip() != "";

    async def load_notes {
        asked.current = (asked.current or 0) + 1;
        mine = asked.current;
        found: list[NoteInfo] = [];
        if query.strip() != "" {
            found = await find_notes(query);
        } elif chosen != 0 {
            found = await shelf_notes(chosen);
        }
        if mine == asked.current {
            notes = found;
        }
    }

    async def load {
        try {
            found = await list_shelves();
            shelves = found;
            if not [s for s in found if s.id == chosen] {
                chosen = found[0].id if found else 0;
            }
            await load_notes();
            problem = "";
        } except RemoteError as e {
            problem = f"Shelfnote could not read its notes: {e.detail}";
        }
        loaded = True;
    }

    async def pick(shelf_id: int) {
        chosen = shelf_id;
        query = "";
        doomed = False;
        if editing != -1 {
            editing = 0;
        }
        await load_notes();
    }

    def start_new_shelf {
        doomed = False;
        editing = -1;
        draft = "";
        focus_field("shelf-edit");
    }

    def start_rename(shelf_id: int) {
        found = [s for s in shelves if s.id == shelf_id];
        if found {
            doomed = False;
            chosen = shelf_id;
            editing = shelf_id;
            draft = found[0].name;
            focus_field("shelf-edit");
        }
    }

    async def commit_edit {
        target = editing;
        name = draft.strip();
        if target == 0 {
            return;
        }
        editing = 0;
        if name == "" {
            return;
        }
        try {
            if target == -1 {
                made = await add_shelf(name);
                chosen = made.id;
                query = "";
            } else {
                await rename_shelf(target, name);
            }
            problem = "";
        } except RemoteError as e {
            problem = e.detail;
        }
        await load();
    }

    async def edit_key(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            await commit_edit();
        } elif e.key == "Escape" {
            e.preventDefault();
            editing = 0;
        }
    }

    async def confirm_delete {
        target = chosen;
        doomed = False;
        try {
            await delete_shelf(target);
            chosen = 0;
            problem = "";
        } except RemoteError as e {
            problem = e.detail;
        }
        await load();
    }

    async def searched(e: any) {
        query = e.target.value;
        await load_notes();
    }

    async def search_key(e: any) {
        if e.key == "Escape" and query != "" {
            e.preventDefault();
            query = "";
            await load_notes();
        }
    }

    async def new_note {
        try {
            made = await add_note(chosen);
            chosen = made.shelf_id;
            query = "";
            await load();
            await show_note(made.id);
        } except RemoteError as e {
            problem = e.detail;
        }
    }

    async def show_note(note_id: int) {
        try {
            if not await open_note(note_id) {
                navigate(f"/note/{note_id}");
            }
        } except RemoteError as e {
            problem = e.detail;
        }
    }

    async def act(what: str) {
        if what == "changed" {
            await load();
        } elif what == "find" {
            focus_field("search");
        } elif what == "new-shelf" {
            start_new_shelf();
        } elif what == "new-note" {
            await new_note();
        }
    }

    async def heard(e: any) {
        await act(e.detail.what);
    }

    async can with entry {
        listener.current = heard;
        window.addEventListener("webwindow", heard);
        await load();
        asked_to: str = new(URLSearchParams, window.location.search).get("do") or "";
        if asked_to {
            window.history.replaceState(None, "", "/");
            await act(asked_to);
        }
    }

    can with exit {
        window.removeEventListener("webwindow", listener.current);
    }

    return <div class="main">
        <aside class="shelves" aria-label="Shelves">
            <header class="pane-head">
                <h1>Shelves</h1>
                <button
                    class="icon"
                    title="New Shelf (Ctrl/⌘ Shift N)"
                    aria-label="New shelf"
                    onClick={start_new_shelf}
                >+</button>
            </header>
            <ul class="shelf-list">
                {[
                    <li class={"shelf chosen" if s.id == chosen else "shelf"}>
                        {<input
                            id="shelf-edit"
                            class="shelf-edit"
                            aria-label="Shelf name"
                            value={draft}
                            onInput={lambda (e: any) { draft = e.target.value; }}
                            onKeyDown={edit_key}
                            onBlur={commit_edit}
                        />
                            if editing == s.id
                            else <button
                                class="shelf-pick"
                                aria-current={"true" if s.id == chosen else None}
                                onClick={lambda { pick(s.id) }}
                                onDblClick={lambda { start_rename(s.id); }}
                            >
                                <span class="shelf-name">{s.name}</span>
                                <span class="count">{s.count}</span>
                            </button>}
                    </li>
                    for s in shelves
                ]}
                {<li class="shelf">
                    <input
                        id="shelf-edit"
                        class="shelf-edit"
                        aria-label="New shelf name"
                        placeholder="Shelf name"
                        value={draft}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                        onKeyDown={edit_key}
                        onBlur={commit_edit}
                    />
                </li>
                    if editing == -1
                    else None}
            </ul>
            {<p class="hint">No shelves yet. Make one with + to keep notes on it.</p>
                if loaded and not shelves and editing != -1
                else None}
            <footer class="pane-foot">
                {<div class="confirm" role="alertdialog" aria-label="Delete shelf">
                    <p>
                            Delete “{shelf_name}”{f" and its {shelf_count} "
                            f"note{'' if shelf_count == 1 else 's'}"
                            if shelf_count
                            else ""}?
                        </p>
                    <div class="row">
                        <button class="danger" onClick={confirm_delete}>Delete</button>
                        <button onClick={lambda { doomed = False; }}>Cancel</button>
                    </div>
                </div>
                    if doomed
                    else <div class="row">
                        <button disabled={chosen == 0} onClick={lambda { start_rename(chosen); }}>
                            Rename
                        </button>
                        <button
                            disabled={chosen == 0}
                            onClick={lambda { doomed = True; }}
                        >Delete</button>
                    </div>}
            </footer>
        </aside>
        <section class="notes" aria-label="Notes">
            <header class="pane-head">
                <h2 class="notes-title">
                    {f"Notes with “{query.strip()}”" if searching else (shelf_name or "Notes")}
                </h2>
                <input
                    id="search"
                    class="search"
                    type="search"
                    placeholder="Search all notes"
                    aria-label="Search notes"
                    value={query}
                    onInput={searched}
                    onKeyDown={search_key}
                />
                <button
                    class="primary"
                    title="New Note (Ctrl/⌘ N)"
                    onClick={new_note}
                >New Note</button>
            </header>
            {<p class="problem" role="alert">{problem}</p> if problem else None}
            <ul class="note-list">
                {[
                    <li>
                        <button class="note-row" onClick={lambda { show_note(n.id) }}>
                            <span class="note-title">{n.title or "Untitled"}</span>
                            <span class="note-meta">
                                {when(n.changed)}
                                {(" · " + names.get(n.shelf_id, "")) if searching else ""}
                            </span>
                            <span class="note-snippet">{n.snippet}</span>
                        </button>
                    </li>
                    for n in notes
                ]}
            </ul>
            {(
                <p class="empty">Nothing matches “{query.strip()}”.</p>
                    if searching
                    else <p class="empty">No notes on this shelf yet. New Note makes one.</p>
            )
                if loaded and not notes and (searching or chosen != 0)
                else None}
        </section>
    </div>;
}
