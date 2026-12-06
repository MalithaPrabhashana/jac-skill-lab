import from store { Entry, add_entry, list_entries, remove_entry, RecentEntries }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        entries = await list_entries();
        draft = localStorage.getItem("journal_draft") or "";
        loading = False;
    }

    async def saveDraft {
        localStorage.setItem("journal_draft", draft);
    }

    async def addEntry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is None {
            error = "Failed to add entry";
            return;
        }
        error = "";
        draft = "";
        localStorage.removeItem("journal_draft");
        await load();
    }

    async def deleteEntry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load();
        }
    }

    def formatDate(ts: int) -> str {
        d = Date(ts * 1000);
        return d.toLocaleDateString() + " " + d.toLocaleTimeString();
    }

    <div class="container">
        <div class="entry-form">
            <h2>What's on your mind?</h2>
            <textarea
                placeholder="Write your journal entry... Your draft is saved automatically."
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    saveDraft();
                }}
                class="journal-textarea"/>
            {error and <div class="error">{error}</div>}
            <button onClick={lambda { addEntry(); }} class="save-button">Save Entry</button>
        </div>

        {loading and <p>Loading entries...</p>}

        {not loading and len(entries) == 0 and <p class="empty-state">No entries yet. Start writing!</p>}

        {not loading and [
            <div class="entry" key={jid(e)}>
                <div class="entry-header">
                    <div class="entry-date">{formatDate(e.created_at)}</div>
                    <button class="entry-delete" onClick={lambda { deleteEntry(jid(e)); }}>Delete</button>
                </div>
                <p>{e.text}</p>
            </div>
            for e in entries
        ]}

        <style>{"""
            .entry-form { background: white; padding: 2rem; border-radius: 4px; margin-bottom: 2rem; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
            .entry-form h2 { margin-bottom: 1rem; }
            .journal-textarea { width: 100%; min-height: 150px; padding: 1rem; border: 1px solid #ddd; border-radius: 4px; font-family: system-ui, -apple-system, sans-serif; font-size: 1rem; margin-bottom: 1rem; }
            .save-button { width: 100%; }
            .empty-state { text-align: center; color: #999; padding: 2rem; }
        """}</style>
    </div>
}
