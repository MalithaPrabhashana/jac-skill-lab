import from main { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        has_unsaved: bool = False;

    can with entry {
        load();
    }

    async def load {
        entries = await list_entries();
    }

    async def add_entry_handler {
        if not draft.strip() {
            return;
        }
        created: Entry | None = None;
        created = await add_entry(draft);
        if created is not None {
            draft = "";
            has_unsaved = False;
            await load();
        }
    }

    async def remove_entry(entry_id: str) {
        ok: bool = False;
        ok = await delete_entry(entry_id);
        if ok {
            await load();
        }
    }

    def on_draft_change(text: str) {
        draft = text;
        has_unsaved = True;
    }

    <>
    <style>{"""
        .journal-container {
            max-width: 800px;
            margin: 0 auto;
            font-family: system-ui, -apple-system, sans-serif;
        }
        .journal-write {
            margin-bottom: 30px;
            padding: 20px;
            background-color: #f5f5f5;
            border-radius: 8px;
            border: 1px solid #ddd;
        }
        .journal-write-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        .journal-write-header h2 {
            margin: 0;
        }
        .draft-indicator {
            font-size: 12px;
            color: #666;
            font-style: italic;
        }
        .journal-textarea {
            width: 100%;
            min-height: 150px;
            padding: 12px;
            border: 1px solid #ccc;
            border-radius: 4px;
            font-family: inherit;
            font-size: 14px;
            box-sizing: border-box;
            resize: vertical;
        }
        .journal-save-btn {
            margin-top: 10px;
            padding: 10px 20px;
            background-color: #1976d2;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-weight: bold;
        }
        .journal-save-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        .journal-entries {
            margin-top: 30px;
        }
        .journal-entry {
            margin-bottom: 15px;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 6px;
            background-color: #fafafa;
        }
        .journal-entry-text {
            margin: 0 0 8px 0;
            white-space: pre-wrap;
            line-height: 1.6;
            word-break: break-word;
        }
        .journal-entry-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .journal-delete-btn {
            padding: 4px 8px;
            background-color: #f44336;
            color: white;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            font-size: 12px;
        }
        .journal-delete-btn:hover {
            background-color: #d32f2f;
        }
        .journal-empty {
            color: #999;
            font-style: italic;
        }
    """}</style>
    <div class="journal-container">
        <div class="journal-write">
            <div class="journal-write-header">
                <h2>Write an entry</h2>
                {has_unsaved and <span class="draft-indicator">✓ Draft</span>}
            </div>
            <textarea class="journal-textarea" value={draft}
                onChange={lambda (e: ChangeEvent) { on_draft_change(e.target.value); }}
                placeholder="What's on your mind?"/>
            <button class="journal-save-btn" onClick={lambda { add_entry_handler(); }} disabled={not draft.strip()}>
                Save Entry
            </button>
        </div>

        <div class="journal-entries">
            <h2>Past entries ({len(entries)})</h2>
            {len(entries) == 0 and <p class="journal-empty">No entries yet. Start writing!</p>}
            <div>
                {[
                    <div key={jid(e)} class="journal-entry">
                        <p class="journal-entry-text">{e.text}</p>
                        <div class="journal-entry-footer">
                            <button class="journal-delete-btn" onClick={lambda { remove_entry(jid(e)); }}>Delete</button>
                        </div>
                    </div>
                    for e in entries
                ]}
            </div>
        </div>
    </div>
    </>
}
