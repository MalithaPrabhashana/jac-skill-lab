import from "@jac/runtime" { Link }
import from store { Note, add_note, list_notes, get_note, update_note, delete_note, toggle_favorite }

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

    async def addNote(e: FormEvent) {
        e.preventDefault();
        note: Note | None = None;
        note = await add_note(title, text);
        if note is None {
            error = "Title and text cannot be empty";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def deleteNote(id: str) {
        ok: bool = False;
        ok = await delete_note(id);
        if ok { await load(); }
    }

    async def toggleFav(id: str) {
        ok: bool = False;
        ok = await toggle_favorite(id);
        if ok { await load(); }
    }

    async def startEdit(id: str) {
        note: Note | None = None;
        note = await get_note(id);
        if note is not None {
            editingId = id;
            editTitle = note.title;
            editText = note.text;
        }
    }

    async def saveEdit {
        ok: bool = False;
        ok = await update_note(editingId if editingId else "", editTitle, editText);
        if ok {
            editingId = None;
            editTitle = "";
            editText = "";
            await load();
        }
    }

    <div style={{"padding": "2rem", "maxWidth": "800px", "margin": "0 auto"}}>
        <h2 style={{"color": "#333", "marginTop": "0"}}>My Notes</h2>

        <div style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 1px 4px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
            <h3 style={{"marginTop": "0", "color": "#555"}}>Add a new note</h3>
            <form onSubmit={addNote}>
                <div style={{"marginBottom": "1rem"}}>
                    <input placeholder="Title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem", "fontWeight": "bold"}}/>
                </div>
                <div style={{"marginBottom": "1rem"}}>
                    <textarea placeholder="Note text" value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "inherit"}}/>
                </div>
                <button type="submit" style={{"background": "#5cb85c", "color": "white", "border": "none", "padding": "0.75rem 1.5rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Add Note
                </button>
            </form>
            {error and <p style={{"color": "#d9534f", "margin": "1rem 0 0 0"}}>{error}</p>}
        </div>

        <div>
            {len(notes) > 0 and [
                <div key={jid(n)} style={{"background": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 1px 4px rgba(0,0,0,0.1)", "marginBottom": "1rem"}}>
                    {<div>
                        <input value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem", "fontWeight": "bold", "marginBottom": "0.5rem"}}/>
                        <textarea value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "inherit", "marginBottom": "0.5rem"}}/>
                        <div style={{"display": "flex", "gap": "0.5rem"}}>
                            <button onClick={lambda { saveEdit(); }} style={{"background": "#5cb85c", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                                Save
                            </button>
                            <button onClick={lambda { editingId = None; }} style={{"background": "#6c757d", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                                Cancel
                            </button>
                        </div>
                    </div> if editingId == jid(n) else <div>
                        <h3 style={{"margin": "0 0 0.5rem 0", "color": "#333"}}>{n.title}</h3>
                        <p style={{"margin": "0.5rem 0 1rem 0", "color": "#666", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{n.text}</p>
                        <div style={{"display": "flex", "gap": "0.5rem", "alignItems": "center"}}>
                            <button onClick={lambda { toggleFav(jid(n)); }} style={{"background": "none", "border": "none", "fontSize": "1.5rem", "cursor": "pointer", "padding": "0"}}>
                                {<>"★"</> if n.favorite else <>"☆"</>}
                            </button>
                            <button onClick={lambda { startEdit(jid(n)); }} style={{"background": "#0275d8", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                                Edit
                            </button>
                            <button onClick={lambda { deleteNote(jid(n)); }} style={{"background": "#d9534f", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                                Delete
                            </button>
                        </div>
                    </div>}
                </div>
                for n in notes
            ]}
            {len(notes) == 0 and <p style={{"color": "#999", "textAlign": "center", "padding": "2rem"}}>No notes yet. Create your first note above!</p>}
        </div>
    </div>
}
