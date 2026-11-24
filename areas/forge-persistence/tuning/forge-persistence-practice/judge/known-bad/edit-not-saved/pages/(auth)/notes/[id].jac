import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, get_note, toggle_favorite, delete_note }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        title: str = "",
        body: str = "",
        saved: bool = False;

    params = useParams();
    nav = useNavigate();
    note_id: str = params["id"];

    can with [note_id] entry {
        saved = False;
        load();
    }

    async def load {
        note = await get_note(note_id);
        title = note.title if note else "";
        body = note.body if note else "";
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        # Reflect the edit in the header right away instead of waiting on a reload.
        note = NoteView(id=note_id, title=title, body=body, favorite=note.favorite if note else False);
        saved = True;
    }

    async def flip_favorite {
        await toggle_favorite(note_id);
        await load();
    }

    async def remove {
        await delete_note(note_id);
        nav("/notes");
    }

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title if note else "Not found"}</h1>
        <form onSubmit={save}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={body}
                placeholder="Text"
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Save</button>
        </form>
        {<p>Saved</p> if saved else None}
        <p>{"This note is a favorite." if note and note.favorite else "This note is not a favorite."}</p>
        <button onClick={lambda { flip_favorite(); }}>
            {"Unmark favorite" if note and note.favorite else "Mark as favorite"}
        </button>
        <button onClick={lambda { remove(); }}>Delete note</button>
    </div>
}
