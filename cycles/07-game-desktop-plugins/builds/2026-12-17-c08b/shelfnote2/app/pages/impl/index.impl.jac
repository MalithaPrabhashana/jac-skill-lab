impl when(t: float) -> str {
    d: any = new(Date, t * 1000.0);
    return str(d.toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}));
}

impl snippet(text: str) -> str {
    return " ".join(text.split())[:140];
}

impl shelf_name(shelves: list[Shelf], shelf_id: int) -> str {
    for s in shelves {
        if s.id == shelf_id {
            return s.name;
        }
    }
    return "";
}

impl page -> JsxPage {
    has shelves: list[Shelf] = [];
    has chosen: int = 0;
    has notes: list[Note] = [];
    has query: str = "";
    has found: list[Note] = [];
    has adding: bool = False;
    has draft: str = "";
    has renaming: bool = False;
    has rename_draft: str = "";
    has problem: str = "";
    has loaded: bool = False;
    has search_box: Ref[any] = Ref(None);
    has new_box: Ref[any] = Ref(None);
    has rename_box: Ref[any] = Ref(None);
    has heard: Ref[any] = Ref(None);

    async def load {
        got = await all_shelves(access_key());
        keep = chosen;
        if not [s for s in got if s.id == keep] {
            keep = got[0].id if got else 0;
        }
        listed: list[Note] = [];
        if keep != 0 {
            listed = await shelf_notes(access_key(), keep);
        }
        shelves = got;
        chosen = keep;
        notes = listed;
        loaded = True;
        if query.strip() != "" {
            asked = query;
            hits = await search_notes(access_key(), asked);
            if asked == query {
                found = hits;
            }
        }
    }

    async def pick(shelf_id: int) {
        chosen = shelf_id;
        renaming = False;
        problem = "";
        query = "";
        found = [];
        await load();
    }

    async def typed(e: any) {
        query = e.target.value;
        asked = query;
        if asked.strip() == "" {
            found = [];
            return;
        }
        hits = await search_notes(access_key(), asked);
        if asked == query {
            found = hits;
        }
    }

    def search_keys(e: any) {
        if e.key == "Escape" {
            query = "";
            found = [];
        }
    }

    def find {
        box = search_box.current;
        if box is not None {
            box.focus();
            box.select();
        }
    }

    def start_adding {
        adding = True;
        draft = "";
        problem = "";
        setTimeout(lambda { new_box.current.focus(); }, 0);
    }

    async def add_shelf(e: any) {
        e.preventDefault();
        if draft.strip() == "" {
            adding = False;
            return;
        }
        done = await make_shelf(access_key(), draft);
        if done.problem != "" {
            problem = done.problem;
            return;
        }
        adding = False;
        draft = "";
        problem = "";
        chosen = done.id;
        query = "";
        found = [];
        await load();
    }

    def new_keys(e: any) {
        if e.key == "Escape" {
            adding = False;
            problem = "";
        }
    }

    def start_renaming {
        renaming = True;
        rename_draft = shelf_name(shelves, chosen);
        problem = "";
        setTimeout(
            lambda {
                rename_box.current.focus();
                rename_box.current.select();
            },
            0,
        );
    }

    async def rename(e: any) {
        e.preventDefault();
        done = await rename_shelf(access_key(), chosen, rename_draft);
        if done.problem != "" {
            problem = done.problem;
            return;
        }
        renaming = False;
        problem = "";
        await load();
    }

    def rename_keys(e: any) {
        if e.key == "Escape" {
            renaming = False;
            problem = "";
        }
    }

    async def delete_shelf {
        name = shelf_name(shelves, chosen);
        count = len(notes);
        held = f" and its {count} note{'' if count == 1 else 's'}" if count else "";
        if not window.confirm(f"Delete the shelf “{name}”{held}? This cannot be undone.") {
            return;
        }
        done = await remove_shelf(access_key(), chosen);
        problem = done.problem;
        await load();
    }

    async def new_note {
        if chosen == 0 {
            made = await make_shelf(access_key(), "Notes");
            chosen = made.id;
        }
        done = await make_note(access_key(), chosen);
        problem = done.problem;
        query = "";
        found = [];
        await load();
    }

    async def move(note_id: int, e: any) {
        target = str(e.target.value);
        if target == "" {
            return;
        }
        done = await move_note(access_key(), note_id, int(target));
        problem = done.problem;
        await load();
    }

    async def delete_note(n: Note) {
        title = n.title if n.title.strip() != "" else "Untitled";
        if not window.confirm(f"Delete the note “{title}”? This cannot be undone.") {
            return;
        }
        done = await remove_note(access_key(), n.id);
        problem = done.problem;
        await load();
    }

    def told(e: any) {
        act(str(e.detail.what));
    }

    def act(what: str) {
        if what == "changed" {
            asyncio.create_task(load());
        } elif what == "find" {
            find();
        } elif what == "new-note" {
            asyncio.create_task(new_note());
        } elif what == "new-shelf" {
            start_adding();
        }
    }

    async can with entry {
        heard.current = told;
        window.addEventListener("webwindow", heard.current);
        await load();
        asked: any = new(URLSearchParams, window.location.search);
        then = asked.get("then");
        if then is not JsNull and then is not None {
            window.history.replaceState(JsNull, "", "/?k=" + access_key());
            act(str(then));
        }
    }

    can with exit {
        window.removeEventListener("webwindow", heard.current);
    }

    searching = query.strip() != "";
    shown = found if searching else notes;
    current = shelf_name(shelves, chosen);

    return <div class="app">
        <aside class="shelves" aria-label="Shelves">
            <h2 class="side-title">Shelves</h2>
            <ul class="shelf-list">
                {[
                    <li>
                        <button
                            class={"shelf" + (" chosen" if s.id == chosen and not searching else "")}
                            aria-current={"true" if s.id == chosen else "false"}
                            title={s.name}
                            onClick={lambda { pick(s.id) }}
                        >
                            <span class="shelf-name">{s.name}</span>
                            <span class="count">{s.count}</span>
                        </button>
                    </li>
                    for s in shelves
                ]}
            </ul>
            {<form class="new-shelf" onSubmit={add_shelf}>
                <input
                    ref={new_box}
                    value={draft}
                    placeholder="Shelf name"
                    aria-label="New shelf name"
                    onInput={lambda (e: any) { draft = e.target.value; }}
                    onKeyDown={new_keys}
                />
                <button type="submit">Add</button>
            </form>
                if adding
                else <button class="add-shelf" onClick={start_adding}>+ New Shelf</button>}
        </aside>
        <main class="notes">
            <div class="bar">
                <input
                    ref={search_box}
                    id="search"
                    type="search"
                    placeholder="Search all notes"
                    aria-label="Search notes"
                    value={query}
                    onInput={typed}
                    onKeyDown={search_keys}
                />
                <button class="primary" onClick={new_note}>New Note</button>
            </div>
            {<div class="head">
                <h1>{len(found)} {"note"
                        if len(found) == 1
                        else "notes"} with “{query.strip()}”</h1>
            </div>
                if searching
                else (
                    <form class="head" onSubmit={rename}>
                        <input
                            ref={rename_box}
                            class="rename"
                            value={rename_draft}
                            aria-label="Shelf name"
                            onInput={lambda (e: any) { rename_draft = e.target.value; }}
                            onKeyDown={rename_keys}
                        />
                        <button type="submit">Save</button>
                        <button
                            type="button"
                            onClick={lambda {
                                renaming = False;
                                problem = "";
                            }}
                        >Cancel</button>
                    </form>
                        if renaming
                        else <div class="head">
                            <h1>{current}</h1>
                            <button
                                class="quiet"
                                disabled={chosen == 0}
                                onClick={start_renaming}
                            >Rename</button>
                            <button
                                class="quiet danger"
                                disabled={chosen == 0}
                                onClick={delete_shelf}
                            >Delete Shelf</button>
                        </div>
                )}
            <p class="problem" role="alert">{problem}</p>
            <p class="empty">
                {""
                    if not loaded or shown
                    else (
                        "No notes match."
                            if searching
                            else "No notes on this shelf yet. Press New Note to write one."
                    )}
            </p>
            <ul class="note-list">
                {[
                    <li class="note">
                        <button class="open" onClick={lambda { open_note(access_key(), n.id) }}>
                            <span class="title">
                                {n.title if n.title.strip() != "" else "Untitled"}
                            </span>
                            <span class="snippet">{snippet(n.text)}</span>
                            <span class="meta">
                                {(shelf_name(shelves, n.shelf_id) + " · " if searching else "")
                                    + when(n.changed)}
                            </span>
                        </button>
                        <select
                            class="move"
                            aria-label="Move to shelf"
                            value=""
                            onChange={lambda (e: any) { move(n.id, e) }}
                        >
                            <option value="">Move to…</option>
                            {[
                                <option value={str(s.id)}>{s.name}</option>
                                for s in shelves
                                if s.id != n.shelf_id
                            ]}
                        </select>
                        <button
                            class="quiet danger"
                            aria-label="Delete note"
                            onClick={lambda { delete_note(n) }}
                        >Delete</button>
                    </li>
                    for n in shown
                ]}
            </ul>
        </main>
    </div>;
}
