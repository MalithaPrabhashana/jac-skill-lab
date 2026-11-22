import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Note, RelatedNote,
    get_note, update_note, delete_note, list_notes,
    link_notes, unlink_notes, get_linked_notes, get_related_notes,
    summarize_note_api
}

glob cardStyle: dict[str, object] = {
    "background": "#fff", "padding": "20px", "borderRadius": "10px",
    "boxShadow": "0 1px 3px rgba(0,0,0,0.06)", "marginBottom": "20px"
};
glob inputStyle: dict[str, object] = {
    "display": "block", "width": "100%", "padding": "10px",
    "marginBottom": "10px", "border": "1px solid #d1d5db",
    "borderRadius": "6px", "boxSizing": "border-box", "fontFamily": "inherit"
};
glob titleInputStyle: dict[str, object] = {
    "display": "block", "width": "100%", "padding": "10px",
    "marginBottom": "10px", "border": "1px solid #d1d5db",
    "borderRadius": "6px", "boxSizing": "border-box", "fontFamily": "inherit",
    "fontSize": "20px", "fontWeight": "600"
};
glob btnStyle: dict[str, object] = {
    "padding": "9px 16px", "background": "#2563eb", "color": "#fff",
    "border": "none", "borderRadius": "6px", "cursor": "pointer",
    "marginRight": "8px"
};
glob dangerBtnStyle: dict[str, object] = {
    "padding": "9px 16px", "background": "#fff", "color": "#dc2626",
    "border": "1px solid #dc2626", "borderRadius": "6px", "cursor": "pointer"
};
glob mutedStyle: dict[str, object] = {"color": "#6b7280"};
glob errorStyle: dict[str, object] = {"color": "#dc2626"};
glob listItemStyle: dict[str, object] = {
    "display": "flex", "alignItems": "center", "justifyContent": "space-between",
    "padding": "10px 0", "borderBottom": "1px solid #eee", "listStyle": "none"
};
glob smallBtnStyle: dict[str, object] = {
    "padding": "5px 10px", "background": "#fff", "color": "#374151",
    "border": "1px solid #d1d5db", "borderRadius": "6px", "cursor": "pointer"
};
glob hopsStyle: dict[str, object] = {"color": "#9ca3af", "fontSize": "13px"};
glob backLinkStyle: dict[str, object] = {"color": "#2563eb", "textDecoration": "none"};
glob summaryBoxStyle: dict[str, object] = {
    "background": "#eff6ff", "padding": "12px", "borderRadius": "8px",
    "marginTop": "10px", "color": "#1e3a8a"
};

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        content: str = "",
        linked: list[Note] = [],
        related: list[RelatedNote] = [],
        otherNotes: list[Note] = [],
        linkTarget: str = "",
        summary: str = "",
        summarizing: bool = False,
        saving: bool = False,
        error: str = "",
        loading: bool = True;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        loading = True;
        summary = "";
        fetched: Note | None = None;
        fetched = await get_note(noteId);
        if fetched is None {
            note = None;
            loading = False;
            return;
        }
        note = fetched;
        title = fetched.title;
        content = fetched.content;

        linkedRes: list[Note] = [];
        linkedRes = await get_linked_notes(noteId);
        linked = linkedRes;

        relatedRes: list[RelatedNote] = [];
        relatedRes = await get_related_notes(noteId);
        related = relatedRes;

        allNotes: list[Note] = [];
        allNotes = await list_notes();
        linkedIds = [jid(n) for n in linked];
        otherNotes = [n for n in allNotes if jid(n) != noteId and jid(n) not in linkedIds];
        if len(otherNotes) > 0 {
            linkTarget = jid(otherNotes[0]);
        } else {
            linkTarget = "";
        }

        loading = False;
    }

    async def save(e: FormEvent) {
        e.preventDefault();
        saving = True;
        ok: bool = False;
        ok = await update_note(noteId, title, content);
        saving = False;
        if not ok {
            error = "A note needs a title.";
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
        if not linkTarget {
            return;
        }
        await link_notes(noteId, linkTarget);
        await load();
    }

    async def removeLink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    async def summarize {
        summarizing = True;
        res: str | None = None;
        res = await summarize_note_api(noteId);
        summarizing = False;
        summary = res if res is not None else "Could not summarize this note.";
    }

    <>
    {loading and <p style={mutedStyle}>Loading...</p>}
    {(not loading and note is None) and <div>
        <p>Note not found.</p>
        <Link to="/" style={backLinkStyle}>Back to notes</Link>
    </div>}
    {(not loading and note is not None) and <div>
        <Link to="/" style={backLinkStyle}>&larr; Back to notes</Link>

        <div style={cardStyle}>
            <form onSubmit={save}>
                <input
                    style={titleInputStyle}
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea
                    style={inputStyle}
                    value={content}
                    rows={8}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                {error and <p style={errorStyle}>{error}</p>}
                <button style={btnStyle} type="submit" disabled={saving}>Save</button>
                <button style={dangerBtnStyle} type="button" onClick={lambda { remove(); }}>Delete note</button>
            </form>
        </div>

        <div style={cardStyle}>
            <h3 style={ {"marginTop": "0"} }>AI summary</h3>
            <button style={btnStyle} onClick={lambda { summarize(); }} disabled={summarizing}>
                {"Summarizing..." if summarizing else "Summarize this note"}
            </button>
            {summary and <p style={summaryBoxStyle}>{summary}</p>}
        </div>

        <div style={cardStyle}>
            <h3 style={ {"marginTop": "0"} }>Linked notes</h3>
            {len(linked) == 0 and <p style={mutedStyle}>No direct links yet.</p>}
            <ul style={ {"padding": "0", "margin": "0"} }>
                {[
                    <li key={jid(n)} style={listItemStyle}>
                        <Link to={"/notes/" + jid(n)} style={backLinkStyle}>{n.title}</Link>
                        <button style={smallBtnStyle} onClick={lambda { removeLink(jid(n)); }}>Unlink</button>
                    </li>
                    for n in linked
                ]}
            </ul>
            {len(otherNotes) > 0 and <div style={ {"marginTop": "14px", "display": "flex", "gap": "8px"} }>
                <select
                    style={ {"flex": "1", "padding": "9px", "border": "1px solid #d1d5db", "borderRadius": "6px"} }
                    value={linkTarget}
                    onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}>
                    {[
                        <option key={jid(n)} value={jid(n)}>{n.title}</option>
                        for n in otherNotes
                    ]}
                </select>
                <button style={btnStyle} onClick={lambda { addLink(); }}>Link note</button>
            </div>}
        </div>

        <div style={cardStyle}>
            <h3 style={ {"marginTop": "0"} }>Related notes</h3>
            <p style={mutedStyle}>Includes notes connected through other notes.</p>
            {len(related) == 0 and <p style={mutedStyle}>No related notes found.</p>}
            <ul style={ {"padding": "0", "margin": "0"} }>
                {[
                    <li key={r.id} style={listItemStyle}>
                        <Link to={"/notes/" + r.id} style={backLinkStyle}>{r.title}</Link>
                        <span style={hopsStyle}>
                            {"direct link" if r.hops == 1 else (str(r.hops) + " notes away")}
                        </span>
                    </li>
                    for r in related
                ]}
            </ul>
        </div>
    </div>}
    </>
}
