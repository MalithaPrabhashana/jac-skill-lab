import from store { Entry, add_entry, list_entries, remove_entry }

def:pub JournalPage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        isSaving: bool = False,
        error: str = "";

    can with entry {
        load_draft();
        load_entries();
    }

    def load_draft {
        saved: str | None = None;
        saved = localStorage.getItem("journal_draft");
        if saved is not None {
            draft = saved;
        }
    }

    async def load_entries {
        entries = await list_entries();
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    async def add_new_entry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        isSaving = True;
        error = "";
        made: Entry | None = None;
        made = await add_entry(draft);
        isSaving = False;
        if made is None {
            error = "Failed to add entry";
            return;
        }
        draft = "";
        localStorage.removeItem("journal_draft");
        await load_entries();
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load_entries();
        }
    }

    <div style={{ maxWidth: "600px", margin: "0 auto" }}>
        <h1>My Journal</h1>

        <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <label style={{ display: "block", marginBottom: "8px", fontWeight: "bold" }}>New Entry</label>
            <textarea
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                placeholder="Write your entry here... (auto-saves as you type)"
                style={{
                    width: "100%",
                    minHeight: "120px",
                    padding: "10px",
                    fontFamily: "inherit",
                    fontSize: "14px",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    boxSizing: "border-box"
                }}
            />
            {error and <p style={{ color: "#d32f2f", margin: "10px 0 0 0" }}>{error}</p>}
            <button
                onClick={lambda { add_new_entry(); }}
                disabled={isSaving}
                style={{
                    marginTop: "10px",
                    padding: "8px 16px",
                    backgroundColor: "#1976d2",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "14px"
                }}
            >
                {"Saving..." if isSaving else "Add Entry"}
            </button>
        </div>

        <h2>Past Entries</h2>
        {<p style={{ color: "#999" }}>No entries yet. Start writing!</p> if len(entries) == 0 else
            <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
                {[
                    <div key={jid(e)} style={{
                        padding: "15px",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        backgroundColor: "#fafafa"
                    }}>
                        <p style={{ margin: "0 0 10px 0", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>
                            {e.text}
                        </p>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                            <button
                                onClick={lambda { delete_entry(jid(e)); }}
                                style={{
                                    padding: "4px 12px",
                                    backgroundColor: "#f44336",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer",
                                    fontSize: "12px"
                                }}
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                    for e in entries
                ]}
            </div>
        }
    </div>
}
