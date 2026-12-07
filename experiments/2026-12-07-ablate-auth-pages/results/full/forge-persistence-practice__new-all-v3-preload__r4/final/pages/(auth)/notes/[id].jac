import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, get_note, update_note, delete_note }

def:pub EditNotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        text: str = "",
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            title = note.title;
            text = note.text;
        }
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_note(noteId, title, text);
        if not ok {
            error = "Failed to save note";
            return;
        }
        nav("/");
    }

    async def remove {
        ok: bool = False;
        ok = await delete_note(noteId);
        if ok {
            nav("/");
        } else {
            error = "Failed to delete note";
        }
    }

    <>
        {note is None and <div style={{"textAlign": "center", "padding": "2rem"}}>
            <p>Note not found</p>
            <Link to="/" style={{"color": "#007bff"}}>Back to notes</Link>
        </div>}
        {note is not None and <div style={{"maxWidth": "600px", "margin": "0 auto"}}>
            <Link to="/" style={{"color": "#007bff", "textDecoration": "none", "marginBottom": "1rem", "display": "inline-block"}}>Back to notes</Link>
            <h1>Edit Note</h1>
            <form onSubmit={save} style={{"marginBottom": "2rem"}}>
                <div style={{"marginBottom": "1rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Title</label>
                    <input placeholder="Note title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box", "fontSize": "1rem"}}/>
                </div>
                <div style={{"marginBottom": "1rem"}}>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Text</label>
                    <textarea placeholder="Note text" value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        style={{"width": "100%", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ccc", "boxSizing": "border-box", "fontSize": "1rem", "minHeight": "200px", "fontFamily": "sans-serif", "resize": "vertical"}}/>
                </div>
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button type="submit" style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Save</button>
                    <button type="button" onClick={lambda { remove(); }} style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>Delete</button>
                </div>
            </form>
            {error and <p style={{"color": "#dc3545"}}>{error}</p>}
        </div>}
    </>
}
