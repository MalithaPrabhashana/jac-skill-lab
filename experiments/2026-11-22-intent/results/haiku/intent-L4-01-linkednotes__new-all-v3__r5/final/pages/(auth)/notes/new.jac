import from "@jac/runtime" { useNavigate, Link }
import from store.notes { create_note }

def:pub NewNotePage -> JsxPage {
    has title: str = "",
        text: str = "",
        error: str = "";

    nav = useNavigate();

    async def save {
        note: any = None;
        note = await create_note(title, text);
        if note is None {
            error = "Title and text are required";
            return;
        }
        nav("/");
    }

    <div style={dict[str, str]({"maxWidth": "800px"})}>
        <div style={dict[str, str]({"marginBottom": "20px"})}>
            <Link to="/" style={dict[str, str]({"color": "#2196F3", "textDecoration": "none"})}>&larr; Back to notes</Link>
        </div>
        <h2>Create a New Note</h2>
        <div style={dict[str, str]({"display": "flex", "flexDirection": "column", "gap": "15px"})}>
            <input placeholder="Note title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "16px", "fontWeight": "bold"})}/>
            <textarea placeholder="Note text..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={dict[str, str]({"padding": "10px", "borderRadius": "4px", "border": "1px solid #ccc", "fontSize": "14px", "minHeight": "400px", "fontFamily": "monospace"})}/>
            {error and <p style={dict[str, str]({"color": "red"})}>{error}</p>}
            <div style={dict[str, str]({"display": "flex", "gap": "10px"})}>
                <button onClick={lambda { save(); }}
                    style={dict[str, str]({"padding": "10px 20px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"})}>
                    Save Note
                </button>
                <Link to="/"
                    style={dict[str, str]({"padding": "10px 20px", "background": "#999", "color": "white", "textDecoration": "none", "borderRadius": "4px", "fontWeight": "bold"})}>
                    Cancel
                </Link>
            </div>
        </div>
    </div>
}
