import from "@jac/runtime" { useNavigate }
import from main { create_note, update_note, delete_note, toggle_favorite, Note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [];
    has newTitle: str = "";
    has newText: str = "";
    has editingId: str | None = None;
    has editTitle: str = "";
    has editText: str = "";

    can with [notes] entry { loadNotes(); }

    async def loadNotes {
        notes = [];
        for n in [root -->][?:Note] {
            notes.append(n);
        }
    }

    async def addNote {
        if not newTitle or not newText {
            return;
        }
        await create_note(newTitle, newText);
        newTitle = "";
        newText = "";
        notes = [];
        await loadNotes();
    }

    async def saveEdit {
        if editingId and editTitle and editText {
            await update_note(editingId, editTitle, editText);
            editingId = None;
            editTitle = "";
            editText = "";
            notes = [];
            await loadNotes();
        }
    }

    async def toggleFav(noteId: str) {
        await toggle_favorite(noteId);
        notes = [];
        await loadNotes();
    }

    async def removeNote(noteId: str) {
        await delete_note(noteId);
        notes = [];
        await loadNotes();
    }

    async def startEdit(noteId: str, title: str, text: str) {
        editingId = noteId;
        editTitle = title;
        editText = text;
    }

    <div style={{"fontFamily": "system-ui, sans-serif"}}>
        <div style={{"marginBottom": "30px", "padding": "20px", "background": "#f9f9f9", "borderRadius": "8px"}}>
            <h2>Create a new note</h2>
            <input
                placeholder="Note title"
                value={newTitle}
                onChange={lambda (e: any) { newTitle = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
            />
            <textarea
                placeholder="Note text"
                value={newText}
                onChange={lambda (e: any) { newText = e.target.value; }}
                style={{"width": "100%", "height": "100px", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "inherit"}}
            />
            <button
                onClick={lambda { addNote(); }}
                style={{"padding": "10px 20px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}
            >Add Note</button>
        </div>

        <div>
            <h2>Your notes</h2>
            {len(notes) == 0 and <p style={{"color": "#999"}}>No notes yet. Create one above!</p>}
            {len(notes) > 0 and <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "15px"}}>
                {for note in notes {
                    noteId = str(note);
                    favIcon = "FAVORITE" if note.is_favorite else "NOTFAV";
                    <div key={noteId}>
                        {editingId == noteId and <div style={{"padding": "15px", "border": "2px solid #2196F3", "borderRadius": "8px", "background": "#fff"}}>
                            <input
                                value={editTitle}
                                onChange={lambda (e: any) { editTitle = e.target.value; }}
                                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}}
                            />
                            <textarea
                                value={editText}
                                onChange={lambda (e: any) { editText = e.target.value; }}
                                style={{"width": "100%", "height": "80px", "padding": "8px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "inherit"}}
                            />
                            <div style={{"display": "flex", "gap": "10px"}}>
                                <button onClick={lambda { saveEdit(); }} style={{"flex": "1", "padding": "8px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save</button>
                                <button onClick={lambda { editingId = None; }} style={{"flex": "1", "padding": "8px", "background": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Cancel</button>
                            </div>
                        </div>}
                        {editingId != noteId and <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "10px"}}>
                                <h3 style={{"margin": "0", "flex": "1"}}>{note.title}</h3>
                                <button
                                    onClick={lambda { toggleFav(noteId); }}
                                    style={{"background": "none", "border": "none", "fontSize": "20px", "cursor": "pointer", "padding": "0", "marginLeft": "10px"}}
                                >{favIcon}</button>
                            </div>
                            <p style={{"margin": "0 0 10px 0", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{note.text}</p>
                            <div style={{"display": "flex", "gap": "8px"}}>
                                <button
                                    onClick={lambda { startEdit(noteId, note.title, note.text); }}
                                    style={{"flex": "1", "padding": "8px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
                                >Edit</button>
                                <button
                                    onClick={lambda { removeNote(noteId); }}
                                    style={{"flex": "1", "padding": "8px", "background": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
                                >Delete</button>
                            </div>
                        </div>}
                    </div>
                }}
            </div>}
        </div>
    </div>
}
