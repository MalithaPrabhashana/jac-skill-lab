import from "@jac/runtime" { useNavigate }
import from store { Note, add_note, list_notes, get_note, update_note, toggle_favorite, delete_note }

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

    async def startEdit(note: Note) {
        editingId = jid(note);
        editTitle = note.title;
        editText = note.text;
    }

    async def saveEdit {
        if not editTitle.strip() or not editText.strip() {
            error = "Title and text are required";
            return;
        }
        if editingId is not None {
            del_ok: bool = False;
            del_ok = await delete_note(editingId);
            if not del_ok {
                error = "Failed to update note (delete)";
                return;
            }
            new_note: Note | None = None;
            new_note = await add_note(editTitle, editText);
            if new_note is None {
                error = "Failed to update note (create)";
                return;
            }
        }
        error = "";
        editingId = None;
        editTitle = "";
        editText = "";
        await load();
    }

    async def cancelEdit {
        editingId = None;
        editTitle = "";
        editText = "";
    }

    async def toggleFav(id: str) {
        ok: bool = False;
        ok = await toggle_favorite(id);
        if ok {
            await load();
        }
    }

    async def removeNote(id: str) {
        ok: bool = False;
        ok = await delete_note(id);
        if ok {
            await load();
        }
    }

    <div>
        <h1>My Notes</h1>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Create Note</h2>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            <textarea placeholder="Note text..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "inherit"}}/>
            <button onClick={lambda { addNote(); }}
                style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Add Note
            </button>
            {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            {len(notes) == 0 and <p style={{"textAlign": "center", "color": "#999"}}>No notes yet. Create one to get started!</p>}
            {[
                <div key={jid(n)} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "15px", "backgroundColor": "#fafafa"}}>
                    {(<div>
                        <input placeholder="Title" value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}/>
                        <textarea placeholder="Note text..." value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "minHeight": "100px", "fontFamily": "inherit"}}/>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button onClick={lambda { saveEdit(); }}
                                style={{"padding": "8px 16px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Save
                            </button>
                            <button onClick={lambda { cancelEdit(); }}
                                style={{"padding": "8px 16px", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Cancel
                            </button>
                        </div>
                    </div>) if editingId == jid(n) else (<div>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <div>
                                <h3 style={{"margin": "0 0 5px 0"}}>{n.title}</h3>
                                <p style={{"margin": "0", "color": "#666", "lineHeight": "1.5"}}>{n.text}</p>
                            </div>
                            <button onClick={lambda { toggleFav(jid(n)); }}
                                style={{"padding": "5px 10px", "backgroundColor": "transparent", "border": "none", "cursor": "pointer", "fontSize": "20px"}}>
                                {"⭐" if n.favorite else "☆"}
                            </button>
                        </div>
                        <div style={{"display": "flex", "gap": "10px", "marginTop": "10px"}}>
                            <button onClick={lambda { startEdit(n); }}
                                style={{"padding": "8px 16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                                Edit
                            </button>
                            <button onClick={lambda { removeNote(jid(n)); }}
                                style={{"padding": "8px 16px", "backgroundColor": "#d32f2f", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                                Delete
                            </button>
                        </div>
                    </div>)}
                </div>
                for n in notes
            ]}
        </div>
    </div>
}
