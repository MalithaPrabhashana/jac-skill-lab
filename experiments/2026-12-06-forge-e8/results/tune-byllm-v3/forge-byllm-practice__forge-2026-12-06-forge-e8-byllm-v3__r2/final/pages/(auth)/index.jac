import from store { Entry, add_entry, remove_entry, ListEntries }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        res: ListEntries = await root spawn ListEntries();
        entries = res.reports;
    }

    async def addEntry(e: FormEvent) {
        e.preventDefault();
        if loading { return; }
        loading = True;
        error = "";
        made: Entry | None = None;
        made = await add_entry(text);
        if made is None {
            error = "Please enter some text";
            loading = False;
            return;
        }
        text = "";
        await load();
        loading = False;
    }

    async def deleteEntry(id: str) {
        await remove_entry(id);
        await load();
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <form onSubmit={addEntry} style={{ marginBottom: "30px" }}>
            <textarea placeholder="Paste text to summarize..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ width: "100%", padding: "10px", minHeight: "100px", fontFamily: "inherit", boxSizing: "border-box", marginBottom: "10px" }}/>
            <button type="submit" disabled={loading}
                style={{ padding: "10px 20px" }}>
                {"Summarizing..." if loading else "Summarize"}
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </form>

        <div>
            {len(entries) == 0 and <p style={{ color: "#666" }}>No summaries yet. Paste some text above to get started!</p>}
            {len(entries) > 0 and <h3>Your summaries</h3>}
            <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
                {[
                    <div key={jid(e)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#fafafa" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                            <div style={{ flex: 1 }}>
                                <h4 style={{ margin: "0 0 5px 0" }}>{e.title}</h4>
                                <p style={{ margin: "0", fontSize: "0.9em", color: "#666" }}>
                                    Tone: <span style={{ fontWeight: "bold", textTransform: "capitalize" }}>{e.tone}</span>
                                </p>
                            </div>
                            <button onClick={lambda { deleteEntry(jid(e)); }} style={{ padding: "5px 10px", background: "#fee", color: "#c33", border: "1px solid #c33", borderRadius: "3px" }}>Delete</button>
                        </div>
                        <ul style={{ margin: "10px 0 0 20px", paddingLeft: 0 }}>
                            {[<li key={bullet} style={{ marginBottom: "5px" }}>{bullet}</li> for bullet in e.bullets]}
                        </ul>
                    </div>
                    for e in entries
                ]}
            </div>
        </div>
    </div>
}
