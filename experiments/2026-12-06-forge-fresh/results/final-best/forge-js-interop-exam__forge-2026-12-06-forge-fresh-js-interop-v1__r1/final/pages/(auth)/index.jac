import from store { Entry, add_entry, list_entries, delete_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "";

    can with entry {
        load_draft();
        load();
    }

    def load_draft {
        saved: str | None = None;
        saved = localStorage.getItem("journal_draft");
        if saved is not None { draft = saved; }
    }

    def save_draft {
        if draft {
            localStorage.setItem("journal_draft", draft);
        } else {
            localStorage.removeItem("journal_draft");
        }
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Entry not saved";
            return;
        }
        error = "";
        draft = "";
        save_draft();
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    async def load {
        entries = await list_entries();
    }

    can with [draft] entry { save_draft(); }

    <div>
        <h1>Personal Journal</h1>
        <form onSubmit={add}>
            <textarea placeholder="Write your entry..." value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}
                rows={6}/>
            <button type="submit">Save Entry</button>
        </form>
        {error and <p>{error}</p>}
        <h2>Past Entries ({len(entries)})</h2>
        {len(entries) == 0 and <p>No entries yet. Write your first one!</p>}
        <ul>
            {[
                <li key={jid(e)}>
                    <p>{e.text}</p>
                    <button onClick={lambda { remove(jid(e)); }}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>
    </div>
}
