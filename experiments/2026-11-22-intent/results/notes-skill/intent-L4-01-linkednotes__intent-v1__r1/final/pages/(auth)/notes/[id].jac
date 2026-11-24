import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, RelatedNotes, get_note, update_note, delete_note, link_notes, unlink_notes, linked_notes, other_notes, related_notes }
import from ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        body: str = "",
        linked: list[Note] = [],
        candidates: list[Note] = [],
        related: RelatedNotes | None = None,
        selectedLink: str = "",
        summary: str = "",
        summarizing: bool = False,
        error: str = "",
        notFound: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry {
        summary = "";
        error = "";
        load();
    }

    async def load {
        found: Note | None = None;
        found = await get_note(noteId);
        if found is None {
            notFound = True;
            note = None;
            return;
        }
        notFound = False;
        note = found;
        title = found.title;
        body = found.body;
        linked = await linked_notes(noteId);
        candidates = await other_notes(noteId);
        related = await related_notes(noteId);
    }

    async def save {
        ok: bool = False;
        ok = await update_note(noteId, title, body);
        if not ok {
            error = "Title cannot be empty.";
            return;
        }
        error = "";
        await load();
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def addLink {
        if not selectedLink {
            return;
        }
        await link_notes(noteId, selectedLink);
        selectedLink = "";
        await load();
    }

    async def removeLink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    async def summarize {
        summarizing = True;
        summary = await summarize_note(noteId);
        summarizing = False;
    }

    <div>
        <Link to="/">Back to notes</Link>
        {notFound and <p>Note not found.</p>}
        {note and <div style={{"marginTop": "16px"}}>
            <input value={title} style={{"fontSize": "1.4em", "fontWeight": "bold", "width": "100%", "marginBottom": "8px"}}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea value={body} rows={8} style={{"width": "100%"}}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}/>
            <div style={{"display": "flex", "gap": "8px", "marginTop": "8px"}}>
                <button onClick={lambda { save(); }}>Save</button>
                <button onClick={lambda { remove(); }}>Delete note</button>
                <button onClick={lambda { summarize(); }} disabled={summarizing}>
                    {"Summarizing..." if summarizing else "Summarize with AI"}
                </button>
            </div>
            {error and <p style={{"color": "crimson"}}>{error}</p>}
            {summary and <div style={{"marginTop": "12px", "padding": "12px", "background": "#f6f6f6", "borderRadius": "6px"}}>
                <h3 style={{"margin": "0 0 8px 0"}}>Summary</h3>
                <p style={{"margin": 0}}>{summary}</p>
            </div>}

            <h3>Linked notes</h3>
            {len(linked) == 0 and <p>No links yet.</p>}
            <ul style={{"listStyle": "none", "padding": 0}}>
                {[
                    <li key={jid(l)} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "6px 0", "borderBottom": "1px solid #eee"}}>
                        <Link to={"/notes/" + jid(l)}>{l.title}</Link>
                        <button onClick={lambda { removeLink(jid(l)); }}>Unlink</button>
                    </li>
                    for l in linked
                ]}
            </ul>
            {len(candidates) > 0 and <div style={{"display": "flex", "gap": "8px", "marginTop": "8px"}}>
                <select value={selectedLink}
                    onChange={lambda (e: ChangeEvent) { selectedLink = e.target.value; }}>
                    <option value="">Link to a note...</option>
                    {[
                        <option key={jid(c)} value={jid(c)}>{c.title}</option>
                        for c in candidates
                    ]}
                </select>
                <button onClick={lambda { addLink(); }}>Link</button>
            </div>}

            <h3>Related notes</h3>
            {related and len(related.direct) == 0 and len(related.indirect) == 0 and <p>No related notes yet.</p>}
            {related and len(related.direct) > 0 and <div>
                <h4>Directly linked</h4>
                <ul style={{"listStyle": "none", "padding": 0}}>
                    {[
                        <li key={jid(r)} style={{"padding": "4px 0"}}><Link to={"/notes/" + jid(r)}>{r.title}</Link></li>
                        for r in related.direct
                    ]}
                </ul>
            </div>}
            {related and len(related.indirect) > 0 and <div>
                <h4>Connected through other notes</h4>
                <ul style={{"listStyle": "none", "padding": 0}}>
                    {[
                        <li key={jid(r)} style={{"padding": "4px 0"}}><Link to={"/notes/" + jid(r)}>{r.title}</Link></li>
                        for r in related.indirect
                    ]}
                </ul>
            </div>}
        </div>}
    </div>
}
