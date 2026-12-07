import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, get_note, update_note }

def:pub EditPage -> JsxPage {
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
            error = "";
        }
    }

    async def saveNote(e: FormEvent) {
        e.preventDefault();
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
        nav("/");
    }

    <div>
        <Link to="/">Back to notes</Link>

        {note is None and <p>Note not found</p>}

        {note is not None and <div>
            <h1>Edit Note</h1>

            <form onSubmit={saveNote}>
                <div>
                    <label>Title</label>
                    <input
                        placeholder="Note title"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; error = ""; }}
                    />
                </div>

                <div>
                    <label>Text</label>
                    <textarea
                        placeholder="Note text"
                        value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; error = ""; }}
                    />
                </div>

                {error and <p>{error}</p>}

                <div>
                    <button type="submit">Save Changes</button>
                    <Link to="/">Cancel</Link>
                </div>
            </form>
        </div>}
    </div>
}
