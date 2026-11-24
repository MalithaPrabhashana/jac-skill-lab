import from "@jac/runtime" { Link, useParams, useNavigate }
import from server.notes { Note, RelatedResult, get_note, update_note, delete_note, link_notes, unlink_notes, get_related_notes, list_notes }
import from server.ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        related: RelatedResult | None = None,
        allNotes: list[Note] = [],
        editing: bool = False,
        editTitle: str = "",
        editText: str = "",
        linkTarget: str = "",
        summary: str = "",
        summarizing: bool = False,
        notFound: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry {
        editing = False;
        summary = "";
        load();
    }

    async def load {
        note = await get_note(noteId);
        if note is None {
            notFound = True;
            return;
        }
        notFound = False;
        related = await get_related_notes(noteId);
        allNotes = await list_notes();
    }

    async def saveEdit {
        await update_note(noteId, editTitle, editText);
        editing = False;
        await load();
    }

    async def removeNote {
        await delete_note(noteId);
        nav("/");
    }

    async def doLink {
        if not linkTarget { return; }
        await link_notes(noteId, linkTarget);
        linkTarget = "";
        await load();
    }

    async def doUnlink (otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    async def doSummarize {
        if summarizing { return; }
        summarizing = True;
        summary = await summarize_note(noteId);
        summarizing = False;
    }

    linkedIds: list[str] = [jid(n) for n in related.direct] if related else [];
    candidates: list[Note] = [n for n in allNotes if jid(n) != noteId and jid(n) not in linkedIds];

    <div>
        <Link to="/">&larr; All notes</Link>
        {notFound and <p>This note was not found.</p>}
        {note and <div>
            {editing and <div style={{display: "flex", flexDirection: "column", gap: "8px", margin: "12px 0"}}>
                <input value={editTitle} onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                <textarea value={editText} rows={8} onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}/>
                <div style={{display: "flex", gap: "8px"}}>
                    <button onClick={lambda { saveEdit(); }}>Save</button>
                    <button onClick={lambda { editing = False; }}>Cancel</button>
                </div>
            </div>}
            {not editing and <div style={{margin: "12px 0"}}>
                <h1>{note.title}</h1>
                <p style={{whiteSpace: "pre-wrap"}}>{note.text}</p>
                <div style={{display: "flex", gap: "8px"}}>
                    <button onClick={lambda {
                        if note is not None {
                            editing = True;
                            editTitle = note.title;
                            editText = note.text;
                        }
                    }}>Edit</button>
                    <button onClick={lambda { removeNote(); }}>Delete</button>
                    <button onClick={lambda { doSummarize(); }} disabled={summarizing}>
                        {"Summarizing..." if summarizing else "Summarize with AI"}
                    </button>
                </div>
            </div>}

            {summary and <div style={{border: "1px solid #88c", borderRadius: "6px", padding: "12px", margin: "12px 0", background: "#eef"}}>
                <strong>AI summary:</strong> {summary}
            </div>}

            <hr/>
            <h2>Link to another note</h2>
            <div style={{display: "flex", gap: "8px", marginBottom: "16px"}}>
                <select value={linkTarget} onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}>
                    <option value="">Choose a note...</option>
                    {[<option key={jid(n)} value={jid(n)}>{n.title}</option> for n in candidates]}
                </select>
                <button onClick={lambda { doLink(); }} disabled={not linkTarget}>Link</button>
            </div>
            {len(candidates) == 0 and len(allNotes) > 1 and <p style={{color: "#888"}}>All other notes are already linked.</p>}

            <h2>Related notes</h2>
            <h3>Directly linked</h3>
            {related and len(related.direct) > 0 and <ul>
                {[
                    <li key={jid(n)}>
                        <Link to={"/notes/" + jid(n)}>{n.title}</Link>
                        <button onClick={lambda { doUnlink(jid(n)); }} style={{marginLeft: "8px"}}>Unlink</button>
                    </li>
                    for n in related.direct
                ]}
            </ul>}
            {related and len(related.direct) == 0 and <p style={{color: "#888"}}>No direct links yet.</p>}

            <h3>Connected through other notes</h3>
            {related and len(related.indirect) > 0 and <ul>
                {[
                    <li key={jid(n)}><Link to={"/notes/" + jid(n)}>{n.title}</Link></li>
                    for n in related.indirect
                ]}
            </ul>}
            {related and len(related.indirect) == 0 and <p style={{color: "#888"}}>No further connections.</p>}
        </div>}
    </div>
}
