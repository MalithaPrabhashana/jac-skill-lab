import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, RelatedResult, get_note, update_note, delete_note, link_notes, unlink_notes, list_linkable_notes, get_related }
import from ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        content: str = "",
        related: RelatedResult | None = None,
        linkable: list[Note] = [],
        selectedLinkId: str = "",
        summary: str = "",
        summarizing: bool = False,
        notFound: bool = False,
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        summary = "";
        note = await get_note(noteId);
        if note is None {
            notFound = True;
            return;
        }
        notFound = False;
        title = note.title;
        content = note.content;
        related = await get_related(noteId);
        linkable = await list_linkable_notes(noteId);
        if len(linkable) > 0 {
            selectedLinkId = jid(linkable[0]);
        } else {
            selectedLinkId = "";
        }
    }

    async def save {
        ok: bool = False;
        ok = await update_note(noteId, title, content);
        if not ok {
            error = "Give the note a title.";
            return;
        }
        error = "";
        await load();
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def doLink {
        if not selectedLinkId {
            return;
        }
        await link_notes(noteId, selectedLinkId);
        await load();
    }

    async def doUnlink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    async def summarize {
        summarizing = True;
        res: str | None = None;
        res = await summarize_note(noteId);
        summary = res if res is not None else "Could not summarize this note.";
        summarizing = False;
    }

    <div>
        <Link to="/">Back to notes</Link>
        {notFound and <p>That note could not be found.</p>}
        {note and <div>
            <div style={{display: "flex", flexDirection: "column", gap: "8px", margin: "16px 0"}}>
                <input value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{fontSize: "1.3em", fontWeight: "bold"}}/>
                <textarea value={content} rows={8}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                {error and <p style={{color: "crimson"}}>{error}</p>}
                <div style={{display: "flex", gap: "8px"}}>
                    <button onClick={lambda { save(); }}>Save</button>
                    <button onClick={lambda { remove(); }}>Delete note</button>
                    <button onClick={lambda { summarize(); }} disabled={summarizing}>
                        {"Summarizing..." if summarizing else "Summarize with AI"}
                    </button>
                </div>
                {summary and <p style={{background: "#f3f3f3", padding: "10px", borderRadius: "6px"}}>{summary}</p>}
            </div>

            <h3>Link to another note</h3>
            <div style={{display: "flex", gap: "8px", marginBottom: "16px"}}>
                {len(linkable) == 0 and <p>No other notes to link to yet.</p>}
                {len(linkable) > 0 and <select value={selectedLinkId}
                    onChange={lambda (e: ChangeEvent) { selectedLinkId = e.target.value; }}>
                    {[<option key={jid(n)} value={jid(n)}>{n.title}</option> for n in linkable]}
                </select>}
                {len(linkable) > 0 and <button onClick={lambda { doLink(); }}>Link</button>}
            </div>

            <h3>Linked notes</h3>
            {related and len(related.direct) == 0 and <p>Not linked to any notes yet.</p>}
            <ul style={{listStyle: "none", padding: 0}}>
                {related and [
                    <li key={jid(n)} style={{display: "flex", alignItems: "center", gap: "8px", margin: "4px 0"}}>
                        <Link to={f"/notes/{jid(n)}"}>{n.title}</Link>
                        <button onClick={lambda { doUnlink(jid(n)); }}>Unlink</button>
                    </li>
                    for n in related.direct
                ]}
            </ul>

            <h3>Also related (through other notes)</h3>
            {related and len(related.indirect) == 0 and <p>No indirect connections yet.</p>}
            <ul style={{listStyle: "none", padding: 0}}>
                {related and [
                    <li key={jid(n)} style={{margin: "4px 0"}}>
                        <Link to={f"/notes/{jid(n)}"}>{n.title}</Link>
                    </li>
                    for n in related.indirect
                ]}
            </ul>
        </div>}
    </div>
}
