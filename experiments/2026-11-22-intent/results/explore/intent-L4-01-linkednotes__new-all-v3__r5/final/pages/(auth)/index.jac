import from "@jac/runtime" { Link }
import from store { Note, add_note, list_notes, delete_note }

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        error: str = "",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        loading = True;
        notes = await list_notes();
        loading = False;
    }

    async def create(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Please enter a title.";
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

    <div className="home-page">
        <section className="compose-card">
            <h2>New note</h2>
            <form onSubmit={create}>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea placeholder="Write your note..." value={text} rows={4}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
                <button type="submit">Add note</button>
            </form>
            {error and <p className="error">{error}</p>}
        </section>

        <section className="notes-list">
            <h2>Your notes</h2>
            {loading and <p className="muted">Loading...</p>}
            {(not loading and len(notes) == 0) and <p className="muted">No notes yet. Write your first one above.</p>}
            <ul>
                {[
                    <li key={jid(n)} className="note-row">
                        <Link to={"/notes/" + jid(n)} className="note-title">{n.title}</Link>
                        <p className="note-preview">{n.text[0:140]}</p>
                        <button className="danger-btn" onClick={lambda { remove(jid(n)); }}>Delete</button>
                    </li>
                    for n in notes
                ]}
            </ul>
        </section>
    </div>
}
