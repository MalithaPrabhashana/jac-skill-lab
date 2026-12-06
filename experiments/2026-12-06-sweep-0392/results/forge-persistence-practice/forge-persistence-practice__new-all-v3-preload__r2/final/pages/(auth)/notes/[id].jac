import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, get_note, update_note }

def:pub EditNotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        text: str = "",
        error: str = "",
        loading: bool = True;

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
        loading = False;
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_note(noteId, title, text);
        if not ok {
            error = "Failed to update note";
            return;
        }
        nav("/");
    }

    <div className="page">
        {loading and <div className="empty">
            <p>Loading...</p>
        </div>}
        {not loading and note is not None and <div>
            <div>
                <h2>Edit Note</h2>
                <form onSubmit={save}>
                    <input placeholder="Note Title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                    <textarea placeholder="Note Content" value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
                    <div>
                        <button type="submit">Save Changes</button>
                        <Link to="/">Cancel</Link>
                    </div>
                </form>
                {error and <p>{error}</p>}
            </div>
        </div>}
        {not loading and note is None and <div className="empty">
            <p>Note not found</p>
            <Link to="/">Back to Notes</Link>
        </div>}
    </div>
}
