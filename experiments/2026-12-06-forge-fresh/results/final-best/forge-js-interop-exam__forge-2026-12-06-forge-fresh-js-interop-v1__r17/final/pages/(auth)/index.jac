import from "@jac/runtime" { useNavigate }
import from store { JournalEntry, add_entry, list_entries, delete_entry, update_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[JournalEntry] = [],
        draft_text: str = "",
        error: str = "",
        save_status: str = "",
        auto_save_id: float | None = None;

    can with entry { load(); start_auto_save(); }

    async def load {
        entries = await list_entries();
        saved: str | None = localStorage.getItem("journal_draft");
        draft_text = saved or "";
    }

    def start_auto_save {
        if auto_save_id is not None { clearInterval(auto_save_id); }
        auto_save_id = setInterval(lambda { save_draft(); }, 2000);
    }

    def save_draft {
        if draft_text {
            localStorage.setItem("journal_draft", draft_text);
            save_status = "Draft saved";
        }
    }

    async def add_entry_handler(e: FormEvent) {
        e.preventDefault();
        if not draft_text.strip() {
            error = "Entry cannot be empty";
            return;
        }
        made: JournalEntry | None = None;
        ts: int = int(Date.now() / 1000);
        made = await add_entry(draft_text, ts);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        draft_text = "";
        localStorage.removeItem("journal_draft");
        save_status = "";
        await load();
    }

    async def delete_handler(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    def format_date(ts: int) -> str {
        d = Date(ts * 1000);
        return d.toLocaleDateString() + " " + d.toLocaleTimeString();
    }

    <div>
        <h1>Today's Entry</h1>
        <form onSubmit={add_entry_handler}>
            <textarea value={draft_text}
                onChange={lambda (e: ChangeEvent) { draft_text = e.target.value; }}
                placeholder="Start writing... Your draft saves automatically every 2 seconds"/>
            <div>
                <div>
                    {error and <p>{error}</p>}
                    {save_status and <p>{save_status}</p>}
                </div>
                <button type="submit">
                    Save Entry
                </button>
            </div>
        </form>

        <h2>Past Entries ({len(entries)})</h2>
        {len(entries) == 0 and <p>No entries yet. Start writing above!</p>}
        <div>
            {[
                <div key={jid(e)}>
                    <div>
                        <div>{format_date(e.created_at)}</div>
                        <button onClick={lambda { delete_handler(jid(e)); }}>
                            Delete
                        </button>
                    </div>
                    <p>{e.text}</p>
                </div>
                for e in entries
            ]}
        </div>
    </div>
}
