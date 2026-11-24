import from "@jac/runtime" { Link }
import from store { Note, list_notes, create_note, delete_note }

def:pub HomePage -> JsxPage {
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
        if not title.strip() {
            error = "Give the note a title.";
            return;
        }
        await create_note(title, content);
        error = "";
        title = "";
        content = "";
        await load();
    }

    async def removeNote(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h2>My Notes</h2>
        <form onSubmit={addNote}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <br/>
            <textarea placeholder="Write your note..." value={content}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
            <br/>
            <button type="submit">Add note</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(n)}>
                    <Link to={"/notes/" + jid(n)}>{n.title}</Link>
                    {" "}
                    <button onClick={lambda { removeNote(jid(n)); }}>Delete</button>
                </li>
                for n in notes
            ]}
        </ul>
        {len(notes) == 0 and <p>No notes yet. Add your first one above.</p>}
    </div>
}
