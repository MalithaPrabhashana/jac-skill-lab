import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        notes = await list_notes();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: NoteSummary | None = None;
        made = await add_note(title, body);
        if made is None {
            error = "Could not add note";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    <div>
        <h1>My notes</h1>
        <form onSubmit={add}>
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
            <button type="submit">Add note</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={n.id}>
                <Link to={f"/notes/{n.id}"}>{("* " if n.favorite else "") + n.title}</Link>
            </li> for n in notes]}
        </ul>
        {<p>You have no notes yet.</p> if not notes else None}
    </div>
}
