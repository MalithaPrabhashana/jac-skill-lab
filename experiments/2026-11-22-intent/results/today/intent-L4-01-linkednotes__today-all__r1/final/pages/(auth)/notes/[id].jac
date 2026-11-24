import from "@jac/runtime" { Link, useNavigate, useParams, useEffect }
import from notes.store {
    NoteView, NoteSummaryView, RelatedNoteView,
    get_note, update_note, delete_note,
    link_notes, unlink_notes, list_notes, get_related_notes,
}
import from notes.ai { summarize_note }
import from components.NavBar { NavBar }

def:pub NoteDetail -> JsxPage {
    params = useParams();
    noteId = params["id"];

    has note: NoteView | None = None,
        loaded: bool = False,
        notFound: bool = False,
        titleDraft: str = "",
        contentDraft: str = "",
        saving: bool = False,
        deleting: bool = False,
        otherNotes: list[NoteSummaryView] = [],
        linkTargetId: str = "",
        linking: bool = False,
        related: list[RelatedNoteView] = [],
        summarizing: bool = False,
        summary: str = "";

    nav = useNavigate();

    async def refreshRelated {
        related = await get_related_notes(noteId, 3);
    }

    async def loadAll -> None {
        loaded = False;
        notFound = False;
        summary = "";
        fetched = await get_note(noteId);
        if fetched is None {
            notFound = True;
            loaded = True;
            return;
        }
        note = fetched;
        titleDraft = fetched.title;
        contentDraft = fetched.content;
        otherNotes = await list_notes();
        await refreshRelated();
        loaded = True;
    }

    async def handleSave {
        saving = True;
        updated = await update_note(noteId, titleDraft, contentDraft);
        if updated is not None {
            note = updated;
        }
        saving = False;
    }

    async def handleDelete {
        deleting = True;
        ok = await delete_note(noteId);
        if ok {
            nav("/notes");
        } else {
            deleting = False;
        }
    }

    async def handleLink(e: any) -> None {
        e.preventDefault();
        if not linkTargetId {
            return;
        }
        linking = True;
        _ = await link_notes(noteId, linkTargetId);
        linkTargetId = "";
        fetched = await get_note(noteId);
        if fetched is not None {
            note = fetched;
        }
        await refreshRelated();
        linking = False;
    }

    async def handleUnlink(targetId: str) {
        _ = await unlink_notes(noteId, targetId);
        fetched = await get_note(noteId);
        if fetched is not None {
            note = fetched;
        }
        await refreshRelated();
    }

    async def handleSummarize {
        summarizing = True;
        result = await summarize_note(noteId);
        if result is not None {
            summary = result;
        }
        summarizing = False;
    }

    def linkTitle(targetId: str) -> str {
        for n in otherNotes {
            if n.id == targetId {
                return n.title;
            }
        }
        for r in related {
            if r.id == targetId {
                return r.title;
            }
        }
        return "Untitled";
    }

    useEffect(
        lambda {
            loadAll();
            return;
        },
        [noteId]
    );

    if not loaded {
        return <div key={noteId}>
            <NavBar />
            <div className="page"><p className="muted">Loading note...</p></div>
        </div>;
    } elif notFound {
        return <div key={noteId}>
            <NavBar />
            <div className="page">
                <p className="muted">That note doesn't exist or isn't yours.</p>
                <Link to="/notes">Back to notes</Link>
            </div>
        </div>;
    } else {
        linkedIds = note.linked_ids if note else [];
        linkable = [n for n in otherNotes if n.id not in linkedIds and n.id != noteId];
        direct = [r for r in related if r.distance == 1];
        indirect = [r for r in related if r.distance > 1];

        return <div key={noteId}>
            <NavBar />
            <div className="page">
                <div className="page-header">
                    <Link to="/notes">← All notes</Link>
                </div>

                <div className="note-editor">
                    <input
                        value={titleDraft}
                        onChange={lambda (e: any) { titleDraft = e.target.value; }}
                        placeholder="Title"
                        style={{"fontSize": "20px", "fontWeight": "600"}}
                    />
                    <textarea
                        value={contentDraft}
                        onChange={lambda (e: any) { contentDraft = e.target.value; }}
                        placeholder="Write your note..."
                    />
                    <div className="row">
                        <button className="btn-primary" onClick={handleSave} disabled={saving}>
                            {"Saving..." if saving else "Save"}
                        </button>
                        <button className="btn-danger" onClick={handleDelete} disabled={deleting}>
                            {"Deleting..." if deleting else "Delete note"}
                        </button>
                    </div>
                </div>

                <div className="section">
                    <h3>AI summary</h3>
                    <button onClick={handleSummarize} disabled={summarizing}>
                        {"Summarizing..." if summarizing else "Summarize this note"}
                    </button>
                    {if summary {
                        <div className="ai-box">{summary}</div>
                    }}
                </div>

                <div className="section">
                    <h3>Linked notes</h3>
                    <div className="chip-list">
                        {for lid in linkedIds {
                            <span key={lid} className="chip">
                                <Link to={f"/notes/{lid}"}>{linkTitle(lid)}</Link>
                                <button onClick={lambda () { handleUnlink(lid); }}>x</button>
                            </span>
                        }}
                        {if len(linkedIds) == 0 {
                            <span className="muted">No links yet.</span>
                        }}
                    </div>
                    {if len(linkable) > 0 {
                        <form className="row" onSubmit={handleLink} style={{"marginTop": "12px"}}>
                            <select
                                value={linkTargetId}
                                onChange={lambda (e: any) { linkTargetId = e.target.value; }}
                            >
                                <option value="">Link to a note...</option>
                                {for n in linkable {
                                    <option key={n.id} value={n.id}>{n.title}</option>
                                }}
                            </select>
                            <button type="submit" disabled={linking or not linkTargetId}>
                                {"Linking..." if linking else "Link"}
                            </button>
                        </form>
                    }}
                </div>

                <div className="section">
                    <h3>Related notes</h3>
                    {if len(direct) == 0 and len(indirect) == 0 {
                        <p className="muted">No related notes found through links yet.</p>
                    }}
                    {if len(direct) > 0 {
                        <div className="related-group">
                            <div className="related-group-label">Directly linked</div>
                            <div className="note-list">
                                {for r in direct {
                                    <Link key={r.id} to={f"/notes/{r.id}"} className="note-row">
                                        <div className="note-row-title">{r.title}</div>
                                    </Link>
                                }}
                            </div>
                        </div>
                    }}
                    {if len(indirect) > 0 {
                        <div className="related-group">
                            <div className="related-group-label">Connected through other notes</div>
                            <div className="note-list">
                                {for r in indirect {
                                    <Link key={r.id} to={f"/notes/{r.id}"} className="note-row">
                                        <div className="note-row-title">{r.title}</div>
                                        <div className="muted">{r.distance} links away</div>
                                    </Link>
                                }}
                            </div>
                        </div>
                    }}
                </div>
            </div>
        </div>;
    }
}
