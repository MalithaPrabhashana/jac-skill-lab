import from "@jac/runtime" { Link }
import from server.notes { Note, create_note, list_notes }

def:pub NotesIndex -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote (e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await create_note(title, text);
        if made is None {
            error = "A title is required.";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    <div>
        <h1>My Notes</h1>
        <form onSubmit={addNote} style={{display: "flex", flexDirection: "column", gap: "8px", marginBottom: "24px"}}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Write your note..." value={text} rows={4}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit">Add note</button>
            {error and <p style={{color: "crimson"}}>{error}</p>}
        </form>
        <ul style={{listStyle: "none", padding: 0}}>
            {[
                <li key={jid(n)} style={{border: "1px solid #ddd", borderRadius: "6px", padding: "12px", marginBottom: "8px"}}>
                    <Link to={"/notes/" + jid(n)}><strong>{n.title}</strong></Link>
                    <p style={{color: "#666", margin: "4px 0 0 0"}}>{n.text[:120]}</p>
                </li>
                for n in notes
            ]}
        </ul>
        {len(notes) == 0 and <p style={{color: "#888"}}>No notes yet. Write your first one above.</p>}
    </div>
}
