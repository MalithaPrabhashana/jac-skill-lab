import from store { Entry, add_entry, list_entries, remove_entry }

def:pub Index -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        saving: bool = False,
        error: str = "";

    styles = {
        "container": {"padding": "2rem", "maxWidth": "900px", "margin": "0 auto"},
        "content": {"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"},
        "editorSection": {"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"},
        "sectionTitle": {"fontSize": "1.25rem", "color": "#333", "marginBottom": "1rem", "marginTop": "0"},
        "textarea": {"width": "100%", "minHeight": "300px", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "1rem", "resize": "vertical", "boxSizing": "border-box"},
        "error": {"color": "#ff6b6b", "marginTop": "0.5rem", "fontSize": "0.9rem"},
        "submitBtn": {"marginTop": "1rem", "width": "100%", "padding": "0.75rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem", "fontWeight": "bold"},
        "entriesSection": {"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"},
        "entriesList": {"display": "flex", "flexDirection": "column", "gap": "1rem"},
        "entryCard": {"padding": "1rem", "backgroundColor": "#f9f9f9", "borderLeft": "4px solid #4CAF50", "borderRadius": "4px"},
        "entryText": {"margin": "0 0 0.5rem 0", "color": "#333", "fontSize": "0.95rem", "lineHeight": "1.5", "whiteSpace": "pre-wrap", "wordWrap": "break-word"},
        "entryFooter": {"display": "flex", "justifyContent": "space-between", "alignItems": "center"},
        "timestamp": {"color": "#999", "fontSize": "0.85rem"},
        "deleteBtn": {"padding": "0.4rem 0.8rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.85rem"},
        "noEntries": {"color": "#999", "fontStyle": "italic", "textAlign": "center", "padding": "2rem 1rem"}
    };

    can with entry {
        load_entries();
        load_draft();
    }

    async def load_entries {
        entries = await list_entries();
    }

    def load_draft {
    }

    def save_draft {
    }

    async def submit_entry {
        if not draft.strip() {
            error = "Entry cannot be empty";
            return;
        }
        saving = True;
        error = "";
        result: Entry | None = None;
        result = await add_entry(draft);
        if result is None {
            error = "Failed to save entry";
            saving = False;
            return;
        }
        draft = "";
        await load_entries();
        saving = False;
    }

    async def delete_entry(id: str) {
        ok: bool = False;
        ok = await remove_entry(id);
        if ok {
            await load_entries();
        }
    }

    <div style={styles["container"]}>
        <div style={styles["content"]}>
            <div style={styles["editorSection"]}>
                <h2 style={styles["sectionTitle"]}>Write a new entry</h2>
                <textarea
                    placeholder="Start typing your thoughts here... (auto-saved as you type)"
                    value={draft}
                    onChange={lambda (e: ChangeEvent) {
                        draft = e.target.value;
                        save_draft();
                    }}
                    style={styles["textarea"]}
                />
                {error and <p style={styles["error"]}>{error}</p>}
                <button
                    onClick={lambda { submit_entry(); }}
                    disabled={saving or not draft.strip()}
                    style={styles["submitBtn"]}
                >
                    {saving and "Saving..." or "Save Entry"}
                </button>
            </div>

            <div style={styles["entriesSection"]}>
                <h2 style={styles["sectionTitle"]}>Past entries</h2>
                {entries and len(entries) > 0 or <p style={styles["noEntries"]}>No entries yet. Start writing!</p>}
                <div style={styles["entriesList"]}>
                    {[
                        <div key={jid(e)} style={styles["entryCard"]}>
                            <p style={styles["entryText"]}>{e.text}</p>
                            <div style={styles["entryFooter"]}>
                                <small style={styles["timestamp"]}>
                                    {"Saved"}
                                </small>
                                <button
                                    onClick={lambda { delete_entry(jid(e)); }}
                                    style={styles["deleteBtn"]}
                                >
                                    Delete
                                </button>
                            </div>
                        </div>
                        for e in entries
                    ]}
                </div>
            </div>
        </div>
    </div>
}
