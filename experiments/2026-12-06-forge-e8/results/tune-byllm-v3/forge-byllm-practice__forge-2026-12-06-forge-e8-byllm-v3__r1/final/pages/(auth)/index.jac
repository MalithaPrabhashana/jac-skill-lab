import from "@jac/runtime" { Link }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;
    has lastAdded: Entry | None = None;

    can with entry { load(); }

    async def load {
        all_entries: list[Entry] = [];
        all_entries = await list_entries();
        entries = [all_entries[len(all_entries) - 1 - i] for i in range(len(all_entries))];
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter text to summarize";
            return;
        }

        error = "";
        loading = True;
        lastAdded = None;

        made: Entry | None = None;
        made = await add_entry(text);

        if made is None {
            error = "Failed to create summary";
            loading = False;
            return;
        }

        lastAdded = made;
        text = "";
        await load();
        loading = False;
    }

    async def remove(id: str) {
        await delete_entry(id);
        await load();
    }

    buttonText: str = "Summarizing..." if loading else "Summarize";

    <div>
        <h1>📋 Briefly</h1>
        <p style={{ color: "#666", marginBottom: "30px" }}>
            Paste any text to get a summary with key points and tone analysis
        </p>

        <form onSubmit={submit} style={{ marginBottom: "30px" }}>
            <div style={{ marginBottom: "10px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>
                    Text to summarize
                </label>
                <textarea
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste email, article, meeting notes, etc."
                    disabled={loading}
                    style={{
                        width: "100%",
                        minHeight: "120px",
                        padding: "10px",
                        fontSize: "14px",
                        boxSizing: "border-box",
                        fontFamily: "system-ui"
                    }}
                />
            </div>

            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}

            <button
                type="submit"
                disabled={loading}
                style={{
                    padding: "10px 20px",
                    fontSize: "16px",
                    backgroundColor: "#0066cc",
                    color: "white",
                    border: "none",
                    borderRadius: "4px"
                }}
            >
                {buttonText}
            </button>
        </form>

        {lastAdded and <div style={{
            backgroundColor: "#f0f8ff",
            border: "1px solid #0066cc",
            borderRadius: "8px",
            padding: "15px",
            marginBottom: "30px"
        }}>
            <h3 style={{ marginTop: 0 }}>{lastAdded.title}</h3>
            <p style={{ color: "#555", fontSize: "14px", marginBottom: "10px" }}>
                <strong>Tone:</strong> {lastAdded.tone}
            </p>
            <ul style={{ margin: "10px 0", paddingLeft: "20px" }}>
                {[<li key={i} style={{ marginBottom: "5px" }}>{lastAdded.bullets[i]}</li> for i in range(len(lastAdded.bullets))]}
            </ul>
        </div>}

        <h2>Your summaries ({len(entries)})</h2>

        {len(entries) == 0 and <p style={{ color: "#999" }}>No summaries yet. Create one above!</p>}

        <div style={{ display: "grid", gap: "15px" }}>
            {[
                <EntryCard key={jid(e)} item={e} onDelete={remove} />
                for e in entries
            ]}
        </div>
    </div>
}

def EntryCard(item: Entry, onDelete: Callable[[str], None]) -> JsxElement {
    toneBackColor: str = "";
    toneTextColor: str = "";

    if item.tone == "positive" {
        toneBackColor = "#d4edda";
        toneTextColor = "#155724";
    } else {
        if item.tone == "negative" {
            toneBackColor = "#f8d7da";
            toneTextColor = "#721c24";
        } else {
            toneBackColor = "#e2e3e5";
            toneTextColor = "#383d41";
        }
    }

    <div style={{
        border: "1px solid #ddd",
        borderRadius: "8px",
        padding: "15px",
        backgroundColor: "#fafafa"
    }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", gap: "10px" }}>
            <div style={{ flex: 1 }}>
                <h3 style={{ margin: "0 0 8px 0" }}>{item.title}</h3>
                <p style={{ margin: 0, color: "#666", fontSize: "12px" }}>
                    Tone: <span style={{
                        display: "inline-block",
                        padding: "2px 6px",
                        borderRadius: "3px",
                        backgroundColor: toneBackColor,
                        color: toneTextColor
                    }}>{item.tone}</span>
                </p>
                <ul style={{ margin: "10px 0 0 0", paddingLeft: "20px", fontSize: "13px" }}>
                    {[<li key={i}>{item.bullets[i]}</li> for i in range(len(item.bullets))]}
                </ul>
            </div>
            <button
                onClick={lambda { onDelete(jid(item)); }}
                style={{
                    padding: "6px 12px",
                    cursor: "pointer",
                    fontSize: "12px",
                    whiteSpace: "nowrap"
                }}
            >
                Delete
            </button>
        </div>
    </div>
}
