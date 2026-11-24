import from "@jac/runtime" { Link, useNavigate }
import from store.notes { list_notes, delete_note }

def:pub HomePage -> JsxPage {
    has notes: list[tuple[str, str, str]] = [];

    can with entry { load(); }

    async def load {
        raw_notes: any = await list_notes();
        notes = [
            (jid(n), n.title, n.text[:100] + "..." if len(n.text) > 100 else n.text)
            for n in raw_notes
        ];
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <div style={dict[str, str]({"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"})}>
            <h2>Your Notes</h2>
            <Link to="/notes/new"
                style={dict[str, str]({"padding": "10px 20px", "background": "#4CAF50", "color": "white", "textDecoration": "none", "borderRadius": "4px", "fontWeight": "bold"})}>
                + New Note
            </Link>
        </div>
        {notes and <ul style={dict[str, str]({"listStyle": "none", "padding": "0"})}>
            {[
                <li key={note_id} style={dict[str, str]({"marginBottom": "15px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "4px", "background": "#f9f9f9"})}>
                    <Link to={"/notes/" + note_id}
                        style={dict[str, str]({"fontSize": "18px", "fontWeight": "bold", "color": "#2196F3", "textDecoration": "none"})}>
                        {title}
                    </Link>
                    <p style={dict[str, str]({"margin": "10px 0 0 0", "color": "#666"})}>{preview}</p>
                    <button onClick={lambda { remove(note_id); }}
                        style={dict[str, str]({"marginTop": "10px", "padding": "5px 10px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"})}>
                        Delete
                    </button>
                </li>
                for (note_id, title, preview) in notes
            ]}
        </ul>} else <p style={dict[str, str]({"textAlign": "center", "color": "#999"})}>No notes yet. Create your first one!</p>
    </div>
}
