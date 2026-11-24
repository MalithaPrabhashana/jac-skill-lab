import from notes_data {
    NoteDetailView, NoteSummaryView, RelatedNoteView,
    get_note, update_note, delete_note, link_notes, unlink_notes, related_notes, list_notes
}
import from ai { NoteSummary, summarize_note }
import from "@jac/runtime" { Link, useParams, useNavigate }

def:pub NoteDetailPage -> JsxPage {
    has note: NoteDetailView | None = None,
        loading: bool = True,
        title: str = "",
        content: str = "",
        saving: bool = False,
        deleting: bool = False,
        error: str = "",
        related: list[RelatedNoteView] = [],
        allOthers: list[NoteSummaryView] = [],
        linkCandidates: list[NoteSummaryView] = [],
        selectedTarget: str = "",
        linking: bool = False,
        summary: NoteSummary | None = None,
        summarizing: bool = False;

    params = useParams();
    noteId = params["id"] or "";
    nav = useNavigate();

    def recomputeLinkCandidates {
        linkedIds = [r.id for r in related if r.distance == 1];
        linkCandidates = [
            o for o in allOthers if o.id != noteId and o.id not in linkedIds
        ];
    }

    async def loadAll -> None {
        loading = True;
        error = "";
        summary = None;
        fetched = await get_note(noteId);
        if fetched is None {
            note = None;
            loading = False;
            return;
        }
        note = fetched;
        title = fetched.title;
        content = fetched.content;
        related = await related_notes(noteId);
        allOthers = await list_notes();
        recomputeLinkCandidates();
        loading = False;
    }

    can with [noteId] entry {
        loadAll();
    }

    async def handleSave -> None {
        if note is None {
            return;
        }
        saving = True;
        error = "";
        updated = await update_note(noteId, title, content);
        if updated is not None {
            note = updated;
        } else {
            error = "Could not save this note.";
        }
        saving = False;
    }

    async def handleDelete -> None {
        if note is None {
            return;
        }
        deleting = True;
        await delete_note(noteId);
        nav("/notes");
    }

    async def handleLink -> None {
        if not selectedTarget {
            return;
        }
        linking = True;
        ok = await link_notes(noteId, selectedTarget);
        if ok {
            selectedTarget = "";
            related = await related_notes(noteId);
            recomputeLinkCandidates();
        }
        linking = False;
    }

    async def handleUnlink(targetId: str) {
        ok = await unlink_notes(noteId, targetId);
        if ok {
            related = await related_notes(noteId);
            recomputeLinkCandidates();
        }
    }

    async def handleSummarize -> None {
        if note is None {
            return;
        }
        summarizing = True;
        summary = await summarize_note(noteId);
        summarizing = False;
    }

    if loading {
        return <div className="page">
            <p className="empty-state">Loading note...</p>
        </div>;
    }

    if note is None {
        return <div className="page">
            <p className="empty-state">This note doesn't exist or was deleted.</p>
            <Link to="/notes">← Back to notes</Link>
        </div>;
    }

    <div className="page">
        <Link to="/notes">← Back to notes</Link>

        <div className="note-header">
            <input
                className="note-title-input"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <div className="note-actions">
                <button onClick={handleSave} disabled={saving}>
                    {"Saving..." if saving else "Save"}
                </button>
                <button className="danger" onClick={handleDelete} disabled={deleting}>
                    {"Deleting..." if deleting else "Delete"}
                </button>
            </div>
        </div>
        <p className="note-timestamp">Last updated {note.updated_at}</p>

        {if error {
            <p className="error-text">{error}</p>
        }}

        <textarea
            className="note-content-input"
            value={content}
            onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
        />

        <div className="panel">
            <h2>AI summary</h2>
            <button onClick={handleSummarize} disabled={summarizing}>
                {"Summarizing..." if summarizing else "Summarize this note"}
            </button>
            {if summary is not None {
                <div className="summary-box">
                    <p>{summary.summary}</p>
                    <ul>
                        {for kp in summary.key_points {
                            <li key={kp}>{kp}</li>
                        }}
                    </ul>
                </div>
            }}
        </div>

        <div className="panel">
            <h2>Link to another note</h2>
            <div className="link-picker">
                <select
                    value={selectedTarget}
                    onChange={lambda (e: ChangeEvent) { selectedTarget = e.target.value; }}
                >
                    <option value="">Choose a note to link...</option>
                    {for o in linkCandidates {
                        <option key={o.id} value={o.id}>{o.title or "Untitled"}</option>
                    }}
                </select>
                <button onClick={handleLink} disabled={linking or not selectedTarget}>
                    {"Linking..." if linking else "Link"}
                </button>
            </div>
            {if len(linkCandidates) == 0 and len(allOthers) > 1 {
                <p className="empty-state">All your other notes are already linked.</p>
            }}
        </div>

        <div className="panel">
            <h2>Related notes</h2>
            {if len(related) == 0 {
                <p className="empty-state">No notes are linked to this one yet.</p>
            }}
            {if len(related) > 0 {
                <ul className="related-list">
                    {for r in related {
                        <li key={r.id} className="related-item">
                            <div className="related-info">
                                <Link to={f"/notes/{r.id}"}>{r.title or "Untitled"}</Link>
                                <span>{r.snippet}</span>
                            </div>
                            {if r.distance == 1 {
                                <span className="badge badge-direct">Linked directly</span>
                            }}
                            {if r.distance > 1 {
                                <span className="badge badge-indirect">{f"{r.distance} notes away"}</span>
                            }}
                            {if r.distance == 1 {
                                <button className="secondary" onClick={lambda { handleUnlink(r.id); }}>
                                    Unlink
                                </button>
                            }}
                        </li>
                    }}
                </ul>
            }}
        </div>
    </div>
}
