import from store { EntrySummary, add_entry, list_entries }

def:pub JournalPage -> JsxPage {
    has entries: list[EntrySummary] = [],
        currentUser: str = "",
        draft: str = "",
        error: str = "",
        saveTimerRef: Ref[any] = Ref(None);

    can with entry {
        stored = localStorage.getItem("currentUser");
        user = stored if stored else "";
        currentUser = user;
        saved = localStorage.getItem("journal_draft_" + user);
        if saved {
            draft = saved;
        }
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def draft_key -> str {
        return "journal_draft_" + currentUser;
    }

    def change_draft(e: ChangeEvent) {
        val = e.target.value;
        draft = val;
        if saveTimerRef.current {
            clearTimeout(saveTimerRef.current);
        }
        saveTimerRef.current = setTimeout(lambda { localStorage.setItem(draft_key(), val); }, 1500);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: EntrySummary | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Could not add entry";
            return;
        }
        error = "";
        draft = "";
        if saveTimerRef.current {
            clearTimeout(saveTimerRef.current);
        }
        localStorage.removeItem(draft_key());
        await load();
    }

    <div>
        <h1>My journal</h1>
        <form onSubmit={add}>
            <textarea
                value={draft}
                placeholder="Write an entry..."
                onChange={change_draft}
            />
            <button type="submit">Save entry</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={en.id}>{en.text}</li> for en in entries]}
        </ul>
        {<p>You have no entries yet.</p> if not entries else None}
    </div>
}
