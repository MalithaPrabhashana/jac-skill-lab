import from "@jac/runtime" { Link }
import from store { Note, create_note, list_notes, delete_note }

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await create_note(title, body);
        if made is None {
            error = "Title cannot be empty.";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h1>My Notes</h1>
        <form onSubmit={add} style={{"display": "flex", "flexDirection": "column", "gap": "8px", "marginBottom": "24px"}}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Write your note..." rows={4} value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}/>
            <button type="submit" style={{"alignSelf": "flex-start"}}>Add note</button>
        </form>
        {error and <p style={{"color": "crimson"}}>{error}</p>}
        {len(notes) == 0 and <p>No notes yet. Write your first one above.</p>}
        <ul style={{"listStyle": "none", "padding": 0}}>
            {[
                <li key={jid(n)} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "10px 0", "borderBottom": "1px solid #eee"}}>
                    <Link to={"/notes/" + jid(n)}>{n.title}</Link>
                    <button onClick={lambda { remove(jid(n)); }}>Delete</button>
                </li>
                for n in notes
            ]}
        </ul>
    </div>
}
