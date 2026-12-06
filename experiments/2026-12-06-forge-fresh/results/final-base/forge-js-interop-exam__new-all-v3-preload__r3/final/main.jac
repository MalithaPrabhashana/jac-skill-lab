import from store { Entry, add_entry, list_entries, remove_entry }

def:pub app() -> JsxElement {
    has draft: str = "",
        entries: list[Entry] = [],
        message: str = "";

    can with entry {
        load_entries();
    }

    async def load_entries {
        entries = await list_entries();
    }

    async def submit_entry(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            message = "Entry cannot be empty";
            return;
        }

        made: Entry | None = None;
        made = await add_entry(draft, 1733445600);
        if made is None {
            message = "Failed to save";
            return;
        }

        message = "Entry saved!";
        draft = "";
        await load_entries();
    }

    async def delete_entry(id: str) {
        await remove_entry(id);
        await load_entries();
    }

    return <div style={dict(maxWidth="600px", margin="0 auto", padding="20px", fontFamily="system-ui")}>
        <h1>My Journal</h1>

        <form onSubmit={submit_entry} style={dict(marginBottom="30px")}>
            <textarea value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}
                placeholder="Write your journal entry..."
                style={dict(width="100%", height="150px", padding="10px", boxSizing="border-box")}/>
            <div style={dict(marginTop="10px")}>
                <button type="submit" style={dict(padding="10px 20px")}>Save</button>
            </div>
            {message and <p style={dict(marginTop="10px")}>{message}</p>}
        </form>

        <h2>Entries</h2>
        {len(entries) == 0 and <p>No entries yet.</p>}
        <ul style={dict(listStyle="none", padding="0")}>
            {[
                <li key={jid(e)} style={dict(marginBottom="15px", padding="10px", border="1px solid #ddd")}>
                    <p>{e.text}</p>
                    <button onClick={lambda { delete_entry(jid(e)); }} style={dict(color="red")}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>
    </div>;
}
