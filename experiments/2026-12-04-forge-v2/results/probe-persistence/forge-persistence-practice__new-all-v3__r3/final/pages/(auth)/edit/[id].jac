import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, get_note, update_note }

def:pub EditPage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        text: str = "",
        error: str = "",
        saved: bool = False;

    params = useParams();
    noteId: str = params["id"];

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is None {
            error = "Note not found";
            return;
        }
        title = note.title;
        text = note.text;
        saved = False;
    }

    async def saveNote {
        if not title.strip() or not text.strip() {
            error = "Title and text are required";
            return;
        }
        ok: bool = False;
        ok = await update_note(noteId, title, text);
        if not ok {
            error = "Failed to save note";
            return;
        }
        saved = True;
        error = "";
    }

    <div>
        {error and <div style={{"backgroundColor": "#ffcccc", "color": "#cc0000", "padding": "1rem", "borderRadius": "4px", "marginBottom": "1rem"}}>
            {error}
        </div>}
        {saved and <div style={{"backgroundColor": "#ccffcc", "color": "#00cc00", "padding": "1rem", "borderRadius": "4px", "marginBottom": "1rem"}}>
            Note saved!
        </div>}
        {note and <div>
            <div style={{"marginBottom": "1rem"}}>
                <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>← Back to Notes</Link>
            </div>
            <input
                placeholder="Note title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; saved = False; }}
                style={{"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1.5rem", "fontWeight": "bold", "boxSizing": "border-box"}}
            />
            <textarea
                placeholder="Note text"
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; saved = False; }}
                style={{"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1rem", "minHeight": "300px", "fontFamily": "inherit", "boxSizing": "border-box"}}
            />
            <button
                onClick={lambda { saveNote(); }}
                style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
            >
                Save
            </button>
        </div>}
    </div>
}
