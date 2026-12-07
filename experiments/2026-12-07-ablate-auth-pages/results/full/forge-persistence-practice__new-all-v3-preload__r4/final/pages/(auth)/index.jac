import from "@jac/runtime" { Link }
import from store { Note, add_note, list_notes, delete_note, toggle_favorite }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Title and text are required";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    async def toggleFav(id: str) {
        await toggle_favorite(id);
        await load();
    }

    <div>
        <h1>Your Notes</h1>

        <form onSubmit={addNote} style={{"marginBottom": "2rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #eee"}}>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Note title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box", "fontSize": "1rem"}}/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <textarea placeholder="Note text" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box", "fontSize": "1rem", "minHeight": "100px", "fontFamily": "sans-serif", "resize": "vertical"}}/>
            </div>
            <button type="submit" style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Add Note</button>
        </form>

        {error and <p style={{"color": "#dc3545", "marginBottom": "1rem"}}>{error}</p>}

        {len(notes) == 0 and <p style={{"color": "#666", "textAlign": "center", "padding": "2rem"}}>No notes yet. Create your first one above!</p>}

        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "1rem"}}>
            {[
                <div key={jid(n)} style={{"padding": "1rem", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "white", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start", "marginBottom": "0.5rem"}}>
                        <Link to={"/notes/" + jid(n)} style={{"textDecoration": "none", "color": "#007bff", "flex": "1"}}>
                            <h3 style={{"margin": "0", "marginRight": "0.5rem"}}>{n.title}</h3>
                        </Link>
                        <button onClick={lambda { toggleFav(jid(n)); }} style={{"background": "none", "border": "none", "fontSize": "1.5rem", "cursor": "pointer", "padding": "0"}}>
                            {n.favorite and "⭐" or "☆"}
                        </button>
                    </div>
                    <p style={{"color": "#666", "margin": "0.5rem 0", "lineHeight": "1.5"}}>{n.text}</p>
                    <div style={{"display": "flex", "gap": "0.5rem", "marginTop": "1rem"}}>
                        <Link to={"/notes/" + jid(n)} style={{"flex": "1", "padding": "0.5rem", "backgroundColor": "#007bff", "color": "white", "textAlign": "center", "borderRadius": "4px", "textDecoration": "none", "cursor": "pointer", "fontSize": "0.9rem"}}>Edit</Link>
                        <button onClick={lambda { remove(jid(n)); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"}}>Delete</button>
                    </div>
                </div>
                for n in notes
            ]}
        </div>
    </div>
}
