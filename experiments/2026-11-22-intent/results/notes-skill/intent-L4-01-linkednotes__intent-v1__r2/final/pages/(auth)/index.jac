import from "@jac/runtime" { Link }
import from store { Note, create_note, ListNotes }

def:pub HomePage -> JsxPage {
    has notesList: list[Note] = [],
        title: str = "",
        content: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListNotes();
        notesList = res.reports;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await create_note(title, content);
        if made is None {
            error = "Give the note a title.";
            return;
        }
        error = "";
        title = "";
        content = "";
        await load();
    }

    <div>
        <h1>My Notes</h1>
        <form onSubmit={add} style={{display: "flex", flexDirection: "column", gap: "8px", marginBottom: "24px"}}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Write your note..." value={content} rows={4}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
            <button type="submit" style={{alignSelf: "flex-start"}}>Add note</button>
            {error and <p style={{color: "crimson"}}>{error}</p>}
        </form>
        {len(notesList) == 0 and <p>No notes yet. Write your first one above.</p>}
        <ul style={{listStyle: "none", padding: 0, display: "flex", flexDirection: "column", gap: "10px"}}>
            {[
                <li key={jid(n)} style={{border: "1px solid #ddd", borderRadius: "8px", padding: "12px"}}>
                    <Link to={f"/notes/{jid(n)}"} style={{fontWeight: "bold", fontSize: "1.1em"}}>{n.title}</Link>
                    <p style={{color: "#555", margin: "6px 0 0"}}>
                        {n.content[0:120]}{"..." if len(n.content) > 120 else ""}
                    </p>
                </li>
                for n in notesList
            ]}
        </ul>
    </div>
}
