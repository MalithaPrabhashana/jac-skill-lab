import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Note,
    RelatedNote,
    get_note,
    update_note,
    delete_note,
    link_notes,
    unlink_notes,
    get_related_notes,
    summarize_note,
    list_notes
}

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        content: str = "",
        related: list[RelatedNote] = [],
        allNotes: list[Note] = [],
        summary: str = "",
        summarizing: bool = False,
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        summary = "";
        note = await get_note(noteId);
        if note is None {
            return;
        }
        title = note.title;
        content = note.content;
        related = await get_related_notes(noteId);
        allNotes = await list_notes();
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await update_note(noteId, title, content);
        if not ok {
            error = "A title is required.";
            return;
        }
        error = "";
        await load();
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def summarize {
        summarizing = True;
        result: str = "";
        result = await summarize_note(noteId);
        summarizing = False;
        summary = result;
    }

    async def doLink(otherId: str) {
        await link_notes(noteId, otherId);
        await load();
    }

    async def doUnlink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    directIds: list[str] = [r.id for r in related if r.depth == 1];
    indirect: list[RelatedNote] = [r for r in related if r.depth > 1];
    candidates: list[Note] = [n for n in allNotes if jid(n) != noteId and jid(n) not in directIds];

    <div>
        {note is None and <p>Note not found.</p>}
        {note and <div>
            <Link to="/">Back to notes</Link>

            <form onSubmit={save} style={{display: "flex", flexDirection: "column", gap: "8px", margin: "16px 0"}}>
                <input value={title} onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea value={content} rows={6} onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                <div style={{display: "flex", gap: "8px"}}>
                    <button type="submit">Save</button>
                    <button type="button" onClick={lambda { summarize(); }} disabled={summarizing}>
                        {"Summarizing..." if summarizing else "Summarize with AI"}
                    </button>
                    <button type="button" onClick={lambda { remove(); }}>Delete note</button>
                </div>
            </form>
            {error and <p style={{color: "red"}}>{error}</p>}
            {summary and <div style={{padding: "12px", border: "1px solid #ddd", borderRadius: "6px", marginBottom: "16px"}}>
                <strong>AI summary:</strong>
                <p>{summary}</p>
            </div>}

            <h3>Linked notes</h3>
            {len(directIds) == 0 and <p>No notes linked yet.</p>}
            <ul>
                {[
                    <li key={r.id}>
                        <Link to={"/notes/" + r.id}>{r.title}</Link>
                        <button onClick={lambda { doUnlink(r.id); }}>Unlink</button>
                    </li>
                    for r in related if r.depth == 1
                ]}
            </ul>

            <h3>Related through other notes</h3>
            {len(indirect) == 0 and <p>No indirectly connected notes.</p>}
            <ul>
                {[
                    <li key={r.id}>
                        <Link to={"/notes/" + r.id}>{r.title}</Link>
                        {" (" + str(r.depth) + " links away)"}
                    </li>
                    for r in indirect
                ]}
            </ul>

            <h3>Link to another note</h3>
            {len(candidates) == 0 and <p>No other notes to link to.</p>}
            <ul>
                {[
                    <li key={jid(n)}>
                        {n.title}
                        <button onClick={lambda { doLink(jid(n)); }}>Link</button>
                    </li>
                    for n in candidates
                ]}
            </ul>
        </div>}
    </div>
}
