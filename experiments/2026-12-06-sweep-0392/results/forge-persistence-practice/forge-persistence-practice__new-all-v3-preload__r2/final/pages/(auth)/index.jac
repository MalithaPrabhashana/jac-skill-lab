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

    async def add(e: FormEvent) {
        e.preventDefault();
        note: Note | None = None;
        note = await add_note(title, text);
        if note is None {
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

    <div className="page">
        <div>
            <h2>Add a New Note</h2>
            <form onSubmit={add}>
                <input placeholder="Note Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea placeholder="Note Content" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
                <button type="submit">Add Note</button>
            </form>
            {error and <p>{error}</p>}
        </div>

        <div>
            {len(notes) > 0 and <div>
                <h2>Your Notes</h2>
                <ul>
                    {[
                        <li key={jid(n)}>
                            <div>
                                <h3>{n.title}</h3>
                                {n.favorite and <span className="star">★</span>}
                                {not n.favorite and <span className="star unfavorite">★</span>}
                            </div>
                            <p>{n.text}</p>
                            <div>
                                <Link to={"/notes/" + jid(n)}>Edit</Link>
                                <button onClick={lambda { toggleFav(jid(n)); }}>
                                    {n.favorite and "Unfavorite" or "Favorite"}
                                </button>
                                <button onClick={lambda { remove(jid(n)); }}>Delete</button>
                            </div>
                        </li>
                        for n in notes
                    ]}
                </ul>
            </div>}
            {len(notes) == 0 and <div className="empty">
                <p>No notes yet. Create your first one above!</p>
            </div>}
        </div>
    </div>
}
