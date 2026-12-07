import from store { Note, add_note, list_notes, update_note, toggle_favorite, delete_note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        editingId: str | None = None,
        editTitle: str = "",
        editText: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        if title.strip() == "" or text.strip() == "" { return; }
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None { return; }
        title = "";
        text = "";
        await load();
    }

    async def startEdit(note: Note) {
        editingId = jid(note);
        editTitle = note.title;
        editText = note.text;
    }

    async def saveEdit {
        if editingId is not None {
            ok: bool = False;
            ok = await update_note(editingId, editTitle, editText);
            if ok {
                editingId = None;
                await load();
            }
        }
    }

    async def cancelEdit {
        editingId = None;
    }

    async def toggleFav(note_id: str) {
        ok: bool = False;
        ok = await toggle_favorite(note_id);
        if ok { await load(); }
    }

    async def removeNote(note_id: str) {
        ok: bool = False;
        ok = await delete_note(note_id);
        if ok { await load(); }
    }

    <div>
        <h1 style={{ marginBottom: "30px" }}>My Notes</h1>

        <form onSubmit={addNote} style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "10px", marginBottom: "10px", fontSize: "16px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box" }}/>
            <textarea placeholder="Note text..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ display: "block", width: "100%", padding: "10px", marginBottom: "10px", fontSize: "16px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "100px", fontFamily: "system-ui" }}/>
            <button type="submit" style={{ padding: "10px 20px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "16px" }}>
                Add Note
            </button>
        </form>

        <div style={{ display: "flex", flexDirection: "column", gap: "15px" }}>
            {[
                <div key={jid(n)} style={{ padding: "15px", backgroundColor: "#fff", border: "1px solid #ddd", borderRadius: "8px" }}>
                    {editingId == jid(n) and <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
                        <input value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={{ padding: "8px", fontSize: "16px", border: "2px solid #0066cc", borderRadius: "4px" }}/>
                        <textarea value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={{ padding: "8px", fontSize: "16px", border: "2px solid #0066cc", borderRadius: "4px", minHeight: "80px", fontFamily: "system-ui" }}/>
                        <div style={{ display: "flex", gap: "10px" }}>
                            <button onClick={lambda { saveEdit(); }} style={{ padding: "8px 16px", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                Save
                            </button>
                            <button onClick={lambda { cancelEdit(); }} style={{ padding: "8px 16px", backgroundColor: "#6c757d", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                Cancel
                            </button>
                        </div>
                    </div>}
                    {editingId != jid(n) and <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
                        <div style={{ flex: "1" }}>
                            <h3 style={{ margin: "0 0 8px 0", color: (n.favorite and "#ff9800" or "#333") }}>{n.title}</h3>
                            <p style={{ margin: "0", color: "#666", whiteSpace: "pre-wrap" }}>{n.text}</p>
                        </div>
                        <div style={{ display: "flex", gap: "8px", marginLeft: "15px", flexShrink: "0" }}>
                            <button onClick={lambda { toggleFav(jid(n)); }}
                                style={{ padding: "6px 12px", backgroundColor: (n.favorite and "#ff9800" or "#ddd"), color: (n.favorite and "white" or "black"), border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                ★
                            </button>
                            <button onClick={lambda { startEdit(n); }} style={{ padding: "6px 12px", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                Edit
                            </button>
                            <button onClick={lambda { removeNote(jid(n)); }} style={{ padding: "6px 12px", backgroundColor: "#dc3545", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                                Delete
                            </button>
                        </div>
                    </div>}
                </div>
                for n in notes
            ]}
        </div>

        {len(notes) == 0 and <p style={{ textAlign: "center", color: "#999", marginTop: "40px" }}>No notes yet. Create one above!</p>}
    </div>
}
