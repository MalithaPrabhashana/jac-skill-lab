import from "@jac/runtime" { Link }
import from store { Note, create_note, list_notes, delete_note }

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        content: str = "",
        error: str = "",
        loading: bool = True;

    can with entry { load(); }

    async def load {
        loading = True;
        notes = await list_notes();
        loading = False;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await create_note(title, content);
        if made is None {
            error = "Please enter a title.";
            return;
        }
        error = "";
        title = "";
        content = "";
        await load();
    }

    async def remove(id: str) {
        await delete_note(id);
        await load();
    }

    <div>
        <h2>Write a note</h2>
        <div className="card">
            <form onSubmit={add}>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea placeholder="What's on your mind?" value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                <button className="primary" type="submit">Save note</button>
            </form>
            {error and <p className="error">{error}</p>}
        </div>

        <h2>My notes</h2>
        {loading and <p className="muted">Loading...</p>}
        {not loading and len(notes) == 0 and <p className="muted">No notes yet. Write your first one above.</p>}
        {[
            <div className="card" key={jid(n)}>
                <div className="note-row">
                    <div>
                        <h3><Link to={"/notes/" + jid(n)}>{n.title}</Link></h3>
                        <p className="snippet">{(n.content[:140] + "...") if len(n.content) > 140 else n.content}</p>
                    </div>
                    <button className="danger" onClick={lambda { remove(jid(n)); }}>Delete</button>
                </div>
            </div>
            for n in notes
        ]}
    </div>
}
