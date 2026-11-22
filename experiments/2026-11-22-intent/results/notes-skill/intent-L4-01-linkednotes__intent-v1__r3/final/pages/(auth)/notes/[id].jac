import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, RelatedNotes, get_note, update_note, delete_note, link_notes, unlink_notes, get_related_notes, list_notes }
import from ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        notFound: bool = False,
        title: str = "",
        content: str = "",
        related: RelatedNotes | None = None,
        allNotes: list[Note] = [],
        linkTarget: str = "",
        summary: str = "",
        summarizing: bool = False,
        saveMsg: str = "",
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        n: Note | None = None;
        n = await get_note(noteId);
        if n is None {
            notFound = True;
            return;
        }
        notFound = False;
        note = n;
        title = n.title;
        content = n.content;
        summary = "";
        related = await get_related_notes(noteId);
        all: list[Note] = await list_notes();
        allNotes = [m for m in all if jid(m) != noteId];
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        updated: Note | None = None;
        updated = await update_note(noteId, title, content);
        if updated is None {
            error = "Please enter a title.";
            return;
        }
        error = "";
        saveMsg = "Saved.";
        await load();
    }

    async def removeNote {
        await delete_note(noteId);
        nav("/");
    }

    async def summarize {
        summarizing = True;
        res: str | None = None;
        res = await summarize_note(noteId);
        summary = res if res is not None else "Could not summarize this note.";
        summarizing = False;
    }

    async def addLink {
        if not linkTarget {
            return;
        }
        await link_notes(noteId, linkTarget);
        linkTarget = "";
        await load();
    }

    async def removeLink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    <div>
    {notFound and <div>
        <p>Note not found.</p>
        <Link to="/">Back to my notes</Link>
    </div>}

    {not notFound and note and <div>
        <Link to="/">Back to my notes</Link>

        <div className="card">
            <form onSubmit={save}>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea placeholder="Content" value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                <div className="row">
                    <button className="primary" type="submit">Save</button>
                    <button className="danger" type="button" onClick={lambda { removeNote(); }}>Delete note</button>
                </div>
            </form>
            {saveMsg and <p className="muted">{saveMsg}</p>}
            {error and <p className="error">{error}</p>}
        </div>

        <div className="card">
            <h3>AI summary</h3>
            <button onClick={lambda { summarize(); }} disabled={summarizing}>
                {"Summarizing..." if summarizing else "Summarize this note"}
            </button>
            {summary and <div className="summary-box">{summary}</div>}
        </div>

        <div className="card">
            <h3>Link to another note</h3>
            <div className="row">
                <select className="link-select" value={linkTarget}
                    onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}>
                    <option value="">Choose a note...</option>
                    {[<option value={jid(m)} key={jid(m)}>{m.title}</option> for m in allNotes]}
                </select>
                <button onClick={lambda { addLink(); }}>Link</button>
            </div>

            <div className="related-group">
                <h4>Directly linked</h4>
                {related and len(related.direct) == 0 and <p className="muted">No links yet.</p>}
                <div className="chip-list">
                    {[
                        <span className="chip" key={jid(m)}>
                            <Link to={"/notes/" + jid(m)}>{m.title}</Link>
                            <button onClick={lambda { removeLink(jid(m)); }}>x</button>
                        </span>
                        for m in (related.direct if related else [])
                    ]}
                </div>
            </div>

            <div className="related-group">
                <h4>Connected through other notes</h4>
                {related and len(related.indirect) == 0 and <p className="muted">None found.</p>}
                <div className="chip-list">
                    {[
                        <span className="chip" key={jid(m)}>
                            <Link to={"/notes/" + jid(m)}>{m.title}</Link>
                        </span>
                        for m in (related.indirect if related else [])
                    ]}
                </div>
            </div>
        </div>
    </div>}
    </div>
}
