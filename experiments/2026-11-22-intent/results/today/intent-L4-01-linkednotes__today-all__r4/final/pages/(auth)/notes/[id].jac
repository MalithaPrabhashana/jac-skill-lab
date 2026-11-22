import from "@jac/runtime" { useParams, useNavigate, Link }
import from store {
    NoteDetail, NoteSummary, RelatedNoteView,
    get_note, update_note, delete_note, list_notes, link_notes, unlink_notes, related_notes
}
import from ai { summarize_note }

def:pub NoteDetailPage -> JsxPage {
    has detail: NoteDetail | None = None, title: str = "", content: str = "",
        loading: bool = True, notFound: bool = False,
        saving: bool = False, deleting: bool = False,
        allNotes: list[NoteSummary] = [], related: list[RelatedNoteView] = [],
        linkTarget: str = "", linking: bool = False,
        summary: str = "", summarizing: bool = False;

    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    async def loadAll {
        loading = True;
        notFound = False;
        d = await get_note(noteId);
        if d is None {
            notFound = True;
            loading = False;
            return;
        }
        detail = d;
        title = d.title;
        content = d.content;
        allNotes = await list_notes();
        related = await related_notes(noteId);
        summary = "";
        loading = False;
    }

    async def handleSave {
        saving = True;
        d = await update_note(noteId, title, content);
        saving = False;
        if d is not None {
            detail = d;
            title = d.title;
        }
        allNotes = await list_notes();
    }

    async def handleDelete {
        deleting = True;
        await delete_note(noteId);
        nav("/notes");
    }

    async def handleLink {
        if len(linkTarget.strip()) == 0 {
            return;
        }
        linking = True;
        await link_notes(noteId, linkTarget);
        linkTarget = "";
        d = await get_note(noteId);
        if d is not None {
            detail = d;
        }
        related = await related_notes(noteId);
        linking = False;
    }

    async def handleUnlink(otherId: str) {
        await unlink_notes(noteId, otherId);
        d = await get_note(noteId);
        if d is not None {
            detail = d;
        }
        related = await related_notes(noteId);
    }

    async def handleSummarize {
        summarizing = True;
        summary = await summarize_note(noteId);
        summarizing = False;
    }

    can with [noteId] entry {
        loadAll();
    }

    if not noteId {
        return <p className="muted">Note not found.</p>;
    }

    if loading {
        return <p className="muted">Loading...</p>;
    }

    if notFound or detail is None {
        return <p className="muted">Note not found. <Link to="/notes">Back to notes</Link></p>;
    }

    linkedIds = [ln.id for ln in detail.linked_notes];
    linkable = [n for n in allNotes if n.id != noteId and n.id not in linkedIds];

    <div className="stack">
        <Link to="/notes" className="muted small">← All notes</Link>

        <div className="card stack">
            <input className="title-input" value={title}
                   onChange={lambda (e: ChangeEvent) { title = e.target.value; }} />
            <textarea className="textarea" value={content}
                      onChange={lambda (e: ChangeEvent) { content = e.target.value; }} />
            <div className="row">
                <button className="btn btn-primary" disabled={saving} onClick={handleSave}>
                    {"Saving..." if saving else "Save"}
                </button>
                <button className="btn btn-danger" disabled={deleting} onClick={handleDelete}>
                    {"Deleting..." if deleting else "Delete note"}
                </button>
            </div>
        </div>

        <div className="card stack">
            <h2 className="section-title">AI summary</h2>
            <div>
                <button className="btn" disabled={summarizing} onClick={handleSummarize}>
                    {"Summarizing..." if summarizing else "Summarize with AI"}
                </button>
            </div>
            {if len(summary) > 0 {
                <p className="muted">{summary}</p>
            }}
        </div>

        <div className="card stack">
            <h2 className="section-title">Linked notes</h2>
            {if len(detail.linked_notes) == 0 {
                <p className="muted small">No links yet.</p>
            } else {
                <ul className="plain">
                    {for ln in detail.linked_notes {
                        <li key={ln.id} className="link-row">
                            <Link to={f"/notes/{ln.id}"}>{ln.title}</Link>
                            <button className="btn btn-link" onClick={lambda () { handleUnlink(ln.id); }}>unlink</button>
                        </li>
                    }}
                </ul>
            }}
            {if len(linkable) > 0 {
                <div className="row">
                    <select className="input" value={linkTarget}
                            onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}>
                        <option value="">Link to another note...</option>
                        {for n in linkable {
                            <option key={n.id} value={n.id}>{n.title}</option>
                        }}
                    </select>
                    <button className="btn btn-primary" disabled={linking} onClick={handleLink}>Link</button>
                </div>
            }}
        </div>

        <div className="card stack">
            <h2 className="section-title">Related notes</h2>
            <p className="muted small">Notes linked to this one, directly or through other notes.</p>
            {if len(related) == 0 {
                <p className="muted small">No related notes found.</p>
            } else {
                <ul className="plain">
                    {for r in related {
                        <li key={r.id} className="related-row">
                            <Link to={f"/notes/{r.id}"}>{r.title}</Link>
                            <span className="hop-badge">
                                {"directly linked" if r.hops == 1 else f"{r.hops} hops away"}
                            </span>
                        </li>
                    }}
                </ul>
            }}
        </div>
    </div>
}
