import from "@jac/runtime" { Link }
import from store { Note, add_note, list_notes, update_note, delete_note, toggle_favorite, get_note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        editingId: str | None = None,
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
        notes = sorted(notes, key=lambda (n: Note) -> int { return -n.created; });
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        if editingId is not None {
            ok: bool = False;
            ok = await update_note(editingId, title, text);
            if not ok {
                error = "Failed to update note";
                return;
            }
            editingId = None;
        } else {
            made: Note | None = None;
            made = await add_note(title, text);
            if made is None {
                error = "Failed to add note";
                return;
            }
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def deleteNote(id: str) {
        ok: bool = False;
        ok = await delete_note(id);
        if not ok {
            error = "Failed to delete note";
            return;
        }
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

    def startEdit(n: Note) {
        editingId = jid(n);
        title = n.title;
        text = n.text;
    }

    def cancelEdit {
        editingId = None;
        title = "";
        text = "";
    }

    <div style={{"padding": "20px 0"}}>
        <div style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": 0, "marginBottom": "20px"}}>
                {editingId is not None and "Edit Note" or "New Note"}
            </h2>
            <form onSubmit={addNote}>
                <div style={{"marginBottom": "15px"}}>
                    <input placeholder="Note title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box", "fontSize": "14px"}}/>
                </div>
                <div style={{"marginBottom": "15px"}}>
                    <textarea placeholder="Note text" value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "borderRadius": "4px", "border": "1px solid #ddd", "boxSizing": "border-box", "minHeight": "120px", "fontFamily": "system-ui, -apple-system, sans-serif", "fontSize": "14px"}}/>
                </div>
                {error and <p style={{"color": "red", "marginBottom": "15px", "fontSize": "14px"}}>{error}</p>}
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                        {editingId is not None and "Update" or "Add"}
                    </button>
                    {editingId is not None and <button type="button" onClick={lambda { cancelEdit(); }} style={{"padding": "10px 20px", "backgroundColor": "#f0f0f0", "color": "#333", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>}
                </div>
            </form>
        </div>

        <div>
            <h2 style={{"marginBottom": "15px"}}>Your Notes ({len(notes)})</h2>
            {len(notes) == 0 and <p style={{"color": "#666"}}>No notes yet. Create one above!</p>}
            {[
                <div key={jid(n)} style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "15px", "borderLeft": (n.favorite and "4px solid #FFD700" or "4px solid #ddd")}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
                        <div style={{"flex": 1}}>
                            <h3 style={{"margin": "0 0 8px 0"}}>{n.title}</h3>
                            <p style={{"margin": 0, "color": "#666", "fontSize": "12px", "whiteSpace": "pre-wrap"}}>{n.text}</p>
                        </div>
                        <div style={{"display": "flex", "gap": "8px", "marginLeft": "10px"}}>
                            <button onClick={lambda { toggleFav(jid(n)); }} style={{"padding": "6px 12px", "backgroundColor": (n.favorite and "#FFD700" or "#f0f0f0"), "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                                {n.favorite and "★" or "☆"}
                            </button>
                            <button onClick={lambda { startEdit(n); }} style={{"padding": "6px 12px", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Edit</button>
                            <button onClick={lambda { deleteNote(jid(n)); }} style={{"padding": "6px 12px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                        </div>
                    </div>
                </div>
                for n in notes
            ]}
        </div>
    </div>
}
