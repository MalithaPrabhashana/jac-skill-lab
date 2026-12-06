import from store { Entry, add_entry, list_entries, remove_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "";

    can with entry { load(); }

    async def load {
        entries = await list_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            return;
        }
        made: Entry | None = None;
        made = await add_entry(draft);
        if made is not None {
            draft = "";
            await load();
        }
    }

    async def remove(id: str) {
        await remove_entry(id);
        await load();
    }

    <div>
        <h1>My Journal</h1>
        <form onSubmit={add}>
            <textarea placeholder="Write your entry here..." value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}>
            </textarea>
            <button type="submit">Save Entry</button>
        </form>
        <h2>Entries</h2>
        <ul>
            {[
                <li key={jid(e)}>
                    {e.text}
                    <button onClick={lambda { remove(jid(e)); }}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>
    </div>
}
