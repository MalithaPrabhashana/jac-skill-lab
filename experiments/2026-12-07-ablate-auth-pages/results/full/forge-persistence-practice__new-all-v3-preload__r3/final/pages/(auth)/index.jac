import from "@jac/runtime" { Link }
import from store { Note, list_notes, add_note, toggle_favorite, delete_note }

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
        if not title.strip() or not text.strip() {
            error = "Title and text are required";
            return;
        }
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Failed to add note";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def toggleFav(id: str) {
        await toggle_favorite(id);
        await load();
    }

    async def deleteNote(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h1>My Notes</h1>

        <div>
            <h2>Create New Note</h2>
            <form onSubmit={addNote}>
                <div>
                    <input
                        placeholder="Note title"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; error = ""; }}
                    />
                </div>
                <div>
                    <textarea
                        placeholder="Note text"
                        value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; error = ""; }}
                    />
                </div>
                {error and <p>{error}</p>}
                <button type="submit">Add Note</button>
            </form>
        </div>

        <div>
            {len(notes) == 0 and <p>No notes yet. Create one to get started!</p>}
            {[
                <div key={jid(n)}>
                    <h3>{n.title}</h3>
                    <p>{n.text}</p>
                    <div>
                        {n.favorite and <button onClick={lambda { toggleFav(jid(n)); }}>Unfavorite (*)</button>}
                        {not n.favorite and <button onClick={lambda { toggleFav(jid(n)); }}>Favorite (o)</button>}
                        <Link to={"/edit/" + jid(n)}>Edit</Link>
                        <button onClick={lambda { deleteNote(jid(n)); }}>Delete</button>
                    </div>
                </div>
                for n in notes
            ]}
        </div>
    </div>
}
