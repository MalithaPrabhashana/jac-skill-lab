import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }
import from store { Note, add_note, list_notes, update_note, toggle_favorite, delete_note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        error: str = "",
        editingId: str | None = None,
        editTitle: str = "",
        editText: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote {
        if not title.strip() or not text.strip() {
            error = "Title and text are required";
            return;
        }
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Failed to add note";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def saveEdit {
        if editingId is None {
            return;
        }
        ok: bool = False;
        ok = await update_note(editingId, editTitle, editText);
        if not ok {
            error = "Failed to update note";
            return;
        }
        error = "";
        editingId = None;
        editTitle = "";
        editText = "";
        await load();
    }

    async def toggleFav(id: str) {
        ok: bool = False;
        ok = await toggle_favorite(id);
        if not ok {
            error = "Failed to toggle favorite";
            return;
        }
        await load();
    }

    async def removeNote(id: str) {
        ok: bool = False;
        ok = await delete_note(id);
        if not ok {
            error = "Failed to delete note";
            return;
        }
        await load();
    }

    def startEdit(note: Note) {
        editingId = jid(note);
        editTitle = note.title;
        editText = note.text;
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px" }}>
        <h1>Keep Notes</h1>

        <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#f9f9f9", borderRadius: "5px", border: "1px solid #ddd" }}>
            <h2 style={{ marginTop: "0" }}>Add a new note</h2>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px" }}/>
            <textarea placeholder="Note text" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px", minHeight: "100px", fontFamily: "inherit" }}/>
            <button id="addNoteBtn" onClick={lambda { addNote(); }} style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "3px" }}>Add Note</button>
            {error and <p style={{ color: "#cc0000", marginTop: "10px" }}>{error}</p>}
        </div>

        {editingId is not None and <div style={{ marginBottom: "30px", padding: "15px", backgroundColor: "#fff9e6", borderRadius: "5px", border: "1px solid #ffcc00" }}>
            <h2 style={{ marginTop: "0" }}>Edit note</h2>
            <input placeholder="Title" value={editTitle}
                onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px" }}/>
            <textarea placeholder="Note text" value={editText}
                onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                style={{ width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "3px", minHeight: "100px", fontFamily: "inherit" }}/>
            <button onClick={lambda { saveEdit(); }}
                style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#cc6600", color: "white", border: "none", borderRadius: "3px", marginRight: "10px" }}>Save</button>
            <button onClick={lambda { editingId = None; }}
                style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#999", color: "white", border: "none", borderRadius: "3px" }}>Cancel</button>
        </div>}

        <h2>Your notes ({len(notes)})</h2>
        {len(notes) == 0 and <p style={{ color: "#999" }}>No notes yet. Create one above!</p>}
        <div>
            {[
                <div key={jid(n)} style={{ marginBottom: "15px", padding: "15px", border: "1px solid #ddd", borderRadius: "5px", backgroundColor: (n.favorite if "#fffacd" else "white") }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                        <h3 style={{ margin: "0 0 5px 0", color: "#333" }}>{n.title}</h3>
                        <div style={{ display: "flex", gap: "5px" }}>
                            <button onClick={lambda { toggleFav(jid(n)); }}
                                style={{ padding: "4px 8px", cursor: "pointer", backgroundColor: (n.favorite if "#ffcc00" else "#e0e0e0"), border: "none", borderRadius: "3px", fontSize: "16px" }}>
                                {n.favorite if "★" else "☆"}
                            </button>
                            <button onClick={lambda { startEdit(n); }}
                                style={{ padding: "4px 8px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "3px" }}>Edit</button>
                            <button onClick={lambda { removeNote(jid(n)); }}
                                style={{ padding: "4px 8px", cursor: "pointer", backgroundColor: "#cc0000", color: "white", border: "none", borderRadius: "3px" }}>Delete</button>
                        </div>
                    </div>
                    <p style={{ margin: "0", whiteSpace: "pre-wrap", color: "#555", lineHeight: "1.5" }}>{n.text}</p>
                </div>
                for n in notes
            ]}
        </div>
    </div>
}
