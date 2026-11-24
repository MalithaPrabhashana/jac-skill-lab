import from "@jac/runtime" { Link }
import from main { list_notes, create_note, delete_note }
import from store.models { Note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        content: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not content.strip() {
            error = "Title and content required";
            return;
        }
        made: Note | None = None;
        made = await create_note(title, content);
        if made is None {
            error = "Failed to create note";
            return;
        }
        error = "";
        title = "";
        content = "";
        await load();
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h1>Your Notes</h1>
        <form onSubmit={addNote} style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
            <div style={{"marginBottom": "10px"}}>
                <input placeholder="Note Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                <textarea placeholder="Note Content" value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "8px", "minHeight": "100px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
            </div>
            <button type="submit" style={{"padding": "8px 15px"}}>Add Note</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>
        <div>
            <h2>{len(notes)} Notes</h2>
            {len(notes) == 0 and <p>No notes yet. Create your first note above!</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(n)} style={{"marginBottom": "10px", "padding": "10px", "border": "1px solid #eee", "borderRadius": "3px"}}>
                        <Link to={"/notes/" + jid(n)} style={{"textDecoration": "none", "color": "#0066cc"}}>
                            <strong>{n.title}</strong>
                        </Link>
                        <p style={{"margin": "5px 0", "color": "#666", "fontSize": "14px"}}>{n.content[:100]}...</p>
                        <button onClick={lambda { remove(jid(n)); }} style={{"padding": "5px 10px", "fontSize": "12px"}}>Delete</button>
                    </li>
                    for n in notes
                ]}
            </ul>
        </div>
    </div>
}
