import from "@jac/runtime" { useLocation }
import from store { Entry, add_entry, list_entries, delete_entry, save_draft, get_draft }

def:pub JournalPage -> JsxPage {
    has text: str = "",
        entries: list[Entry] = [],
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        entries = await list_entries();
        draft: str = "";
        draft = await get_draft();
        text = draft;
    }

    async def on_text_change(new_text: str) {
        text = new_text;
        await save_draft(text);
    }

    async def save_entry {
        if not text.strip() {
            error = "Cannot save empty entry";
            return;
        }
        made: Entry | None = None;
        made = await add_entry(text);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        error = "";
        text = "";
        await save_draft("");
        await load();
    }

    async def delete_one(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if not ok {
            error = "Failed to delete entry";
            return;
        }
        await load();
    }

    <div>
        <h1>My Journal</h1>
        <div>
            <textarea placeholder="Write your thoughts here..." value={text}
                onChange={lambda (e: ChangeEvent) { on_text_change(e.target.value); }}/>
            <button onClick={lambda { save_entry(); }}>Save Entry</button>
        </div>
        {error and <p>{error}</p>}
        <h2>Past Entries</h2>
        <ul>
            {[
                <li key={jid(e)}>
                    <p>{e.text}</p>
                    <button onClick={lambda { delete_one(jid(e)); }}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>
    </div>
}
