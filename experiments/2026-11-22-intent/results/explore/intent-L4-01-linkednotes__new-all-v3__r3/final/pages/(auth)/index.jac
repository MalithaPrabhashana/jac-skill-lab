import from "@jac/runtime" { Link }
import from store { Note, create_note, list_notes }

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
        made: Note | None = None;
        made = await create_note(title, content);
        if made is None {
            error = "A title is required.";
            return;
        }
        error = "";
        title = "";
        content = "";
        await load();
    }

    <div>
        <h2>New note</h2>
        <form onSubmit={addNote} style={{display: "flex", flexDirection: "column", gap: "8px", marginBottom: "24px"}}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Write your note..." value={content} rows={4}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
            <button type="submit">Add note</button>
        </form>
        {error and <p style={{color: "red"}}>{error}</p>}

        <h2>My notes</h2>
        {len(notes) == 0 and <p>No notes yet. Write your first one above.</p>}
        <ul style={{listStyle: "none", padding: 0}}>
            {[
                <li key={jid(n)} style={{border: "1px solid #ddd", borderRadius: "6px", padding: "12px", marginBottom: "8px"}}>
                    <Link to={"/notes/" + jid(n)}><strong>{n.title}</strong></Link>
                    <p style={{color: "#555", margin: "4px 0 0 0"}}>
                        {n.content[:140] + "..." if len(n.content) > 140 else n.content}
                    </p>
                </li>
                for n in notes
            ]}
        </ul>
    </div>
}
