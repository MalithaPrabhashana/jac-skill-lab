import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Note, RelatedNote,
    get_note, update_note, delete_note,
    direct_links, linkable_notes, related_notes, link_notes, unlink_notes
}
import from ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        notFound: bool = False,
        linked: list[Note] = [],
        related: list[RelatedNote] = [],
        candidates: list[Note] = [],
        selectedLinkId: str = "",
        editing: bool = False,
        editTitle: str = "",
        editText: str = "",
        summary: str = "",
        summarizing: bool = False,
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is None {
            notFound = True;
            return;
        }
        notFound = False;
        linked = await direct_links(noteId);
        related = await related_notes(noteId);
        candidates = await linkable_notes(noteId);
        editTitle = note.title;
        editText = note.text;
        summary = "";
        editing = False;
        error = "";
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_note(noteId, editTitle, editText);
        if not ok {
            error = "Please enter a title.";
            return;
        }
        await load();
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def addLink {
        if not selectedLinkId { return; }
        await link_notes(noteId, selectedLinkId);
        selectedLinkId = "";
        await load();
    }

    async def removeLink(id: str) {
        await unlink_notes(noteId, id);
        await load();
    }

    async def summarize {
        summarizing = True;
        summary = await summarize_note(noteId);
        summarizing = False;
    }

    indirect = [r for r in related if r.distance > 1];

    <div className="note-page">
        <Link to="/" className="back-link">← All notes</Link>

        {notFound and <p>Note not found.</p>}

        {note is not None and <div className="note-content">
            {not editing and <div className="note-view">
                <div className="note-header">
                    <h1>{note.title}</h1>
                    <div className="note-actions">
                        <button onClick={lambda { editing = True; }}>Edit</button>
                        <button className="danger-btn" onClick={lambda { remove(); }}>Delete</button>
                    </div>
                </div>
                <p className="note-body">{note.text}</p>
            </div>}

            {editing and <form className="note-edit" onSubmit={save}>
                <input value={editTitle} onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                <textarea rows={8} value={editText} onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}/>
                {error and <p className="error">{error}</p>}
                <div className="note-actions">
                    <button type="submit">Save</button>
                    <button type="button" onClick={lambda { editing = False; error = ""; }}>Cancel</button>
                </div>
            </form>}

            <section className="ai-card">
                <h2>AI summary</h2>
                <button onClick={lambda { summarize(); }} disabled={summarizing}>
                    {"Summarizing..." if summarizing else "Summarize this note"}
                </button>
                {summary and <p className="summary-text">{summary}</p>}
            </section>

            <section className="link-card">
                <h2>Link to another note</h2>
                {len(candidates) == 0 and <p className="muted">No other notes to link yet.</p>}
                {len(candidates) > 0 and <div className="link-form">
                    <select value={selectedLinkId} onChange={lambda (e: ChangeEvent) { selectedLinkId = e.target.value; }}>
                        <option value="">Choose a note...</option>
                        {[<option key={jid(n)} value={jid(n)}>{n.title}</option> for n in candidates]}
                    </select>
                    <button onClick={lambda { addLink(); }}>Link</button>
                </div>}
            </section>

            <section className="related-card">
                <h2>Linked notes</h2>
                {len(linked) == 0 and <p className="muted">No linked notes yet.</p>}
                <ul>
                    {[
                        <li key={jid(n)}>
                            <Link to={"/notes/" + jid(n)}>{n.title}</Link>
                            <button className="unlink-btn" onClick={lambda { removeLink(jid(n)); }}>Unlink</button>
                        </li>
                        for n in linked
                    ]}
                </ul>

                <h2>Also related (through other notes)</h2>
                {len(indirect) == 0 and <p className="muted">No indirectly related notes.</p>}
                <ul>
                    {[
                        <li key={jid(r.note)}>
                            <Link to={"/notes/" + jid(r.note)}>{r.note.title}</Link>
                            <span className="distance-tag">{str(r.distance)} hops away</span>
                        </li>
                        for r in indirect
                    ]}
                </ul>
            </section>
        </div>}
    </div>
}
