import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Note, add_note, edit_note, toggle_favorite, delete_note, ListNotes }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        newTitle: str = "",
        newText: str = "",
        editingId: str | None = None,
        editTitle: str = "",
        editText: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() { nav("/login"); }
        load();
    }

    async def load {
        res = root spawn ListNotes();
        notes = res.reports;
        error = "";
    }

    async def addNote {
        if not newTitle.strip() or not newText.strip() {
            error = "Title and text are required";
            return;
        }
        made: Note | None = None;
        made = await add_note(newTitle, newText);
        if made is None {
            error = "Failed to add note";
            return;
        }
        newTitle = "";
        newText = "";
        await load();
    }

    async def updateNote {
        if editingId is not None {
            if not editTitle.strip() or not editText.strip() {
                error = "Title and text are required";
                return;
            }
            ok: bool = False;
            ok = await edit_note(editingId, editTitle, editText);
            if not ok {
                error = "Failed to update note";
                return;
            }
            editingId = None;
            editTitle = "";
            editText = "";
            await load();
        }
    }

    def doEditStart(noteId: str, title: str, text: str) {
        editingId = noteId;
        editTitle = title;
        editText = text;
    }

    async def toggleFav(noteId: str) {
        ok: bool = False;
        ok = await toggle_favorite(noteId);
        if ok { await load(); }
    }

    async def removeNote(noteId: str) {
        ok: bool = False;
        ok = await delete_note(noteId);
        if ok { await load(); }
    }

    <div>
        <h1>My Notes</h1>

        {editingId is None and <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Add New Note</h2>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <input
                    placeholder="Note title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{"padding": "8px", "fontSize": "14px"}}
                />
                <textarea
                    placeholder="Note text"
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{"padding": "8px", "fontSize": "14px", "minHeight": "100px"}}
                />
                <button onClick={lambda { addNote(); }} style={{"padding": "8px", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    {"Adding..." if error else "Add Note"}
                </button>
            </div>
        </div>}

        {editingId is not None and <div style={{"marginBottom": "30px", "padding": "15px", "backgroundColor": "#fff3cd", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Edit Note</h2>
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <input
                    placeholder="Note title"
                    value={editTitle}
                    onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                    style={{"padding": "8px", "fontSize": "14px"}}
                />
                <textarea
                    placeholder="Note text"
                    value={editText}
                    onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                    style={{"padding": "8px", "fontSize": "14px", "minHeight": "100px"}}
                />
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { updateNote(); }} style={{"padding": "8px", "cursor": "pointer", "backgroundColor": "#ffc107", "border": "none", "borderRadius": "4px"}}>
                        Save
                    </button>
                    <button onClick={lambda { editingId = None; }} style={{"padding": "8px", "cursor": "pointer", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px"}}>
                        Cancel
                    </button>
                </div>
            </div>
        </div>}

        {error and <p style={{"color": "red"}}>{error}</p>}

        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
            {[
                (n.is_favorite and
                    <div key={jid(n)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#fffacd"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <h3 style={{"margin": "0 0 10px 0", "flex": "1"}}>{n.title}</h3>
                            <button onClick={lambda { toggleFav(jid(n)); }} style={{"padding": "2px 6px", "cursor": "pointer", "fontSize": "16px", "backgroundColor": "transparent", "border": "none"}}>⭐</button>
                        </div>
                        <p style={{"margin": "0 0 10px 0", "whiteSpace": "preWrap", "wordWrap": "break-word"}}>{n.text}</p>
                        <div style={{"display": "flex", "gap": "5px"}}>
                            <button onClick={lambda { doEditStart(jid(n), n.title, n.text); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px"}}>Edit</button>
                            <button onClick={lambda { removeNote(jid(n)); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px"}}>Delete</button>
                        </div>
                    </div>
                or <div key={jid(n)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <h3 style={{"margin": "0 0 10px 0", "flex": "1"}}>{n.title}</h3>
                        <button onClick={lambda { toggleFav(jid(n)); }} style={{"padding": "2px 6px", "cursor": "pointer", "fontSize": "16px", "backgroundColor": "transparent", "border": "none"}}>☆</button>
                    </div>
                    <p style={{"margin": "0 0 10px 0", "whiteSpace": "preWrap", "wordWrap": "break-word"}}>{n.text}</p>
                    <div style={{"display": "flex", "gap": "5px"}}>
                        <button onClick={lambda { doEditStart(jid(n), n.title, n.text); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px"}}>Edit</button>
                        <button onClick={lambda { removeNote(jid(n)); }} style={{"padding": "5px 10px", "cursor": "pointer", "fontSize": "12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px"}}>Delete</button>
                    </div>
                </div>)
                for n in sorted(notes, key=lambda (note: Note) -> int { return (not note.is_favorite) and 1 or 0; })
            ]}
        </div>

        {len(notes) == 0 and editingId is None and <p style={{"textAlign": "center", "color": "#999"}}>No notes yet. Create one to get started!</p>}
    </div>
}
