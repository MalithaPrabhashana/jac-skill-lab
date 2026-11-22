import from "@jac/runtime" { useParams, useNavigate, useEffect, Link }
import from ....notes {
    NoteView, RelatedNoteView,
    get_note, update_note, delete_note, list_notes,
    related_notes, link_notes, unlink_notes
}
import from ....ai { summarize_note }
import from ....components.NavBar { NavBar }

def:pub NoteDetailPage -> JsxPage {
    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        title: str = "",
        content: str = "",
        allNotes: list[NoteView] = [],
        related: list[RelatedNoteView] = [],
        linkTargetId: str = "",
        summary: str = "",
        error: str = "",
        loaded: bool = False,
        saving: bool = False,
        linking: bool = False,
        summarizing: bool = False;

    async def loadAll {
        loaded = False;
        note = None;
        error = "";
        if not noteId {
            error = "Note not found.";
            loaded = True;
            return;
        }
        fetched: NoteView | None = None;
        try {
            fetched = await get_note(noteId);
            allNotes = await list_notes();
            related = await related_notes(noteId);
        } except Exception {
            error = "Could not load this note.";
            loaded = True;
            return;
        }
        if fetched is None {
            error = "Note not found.";
            loaded = True;
            return;
        }
        note = fetched;
        title = fetched.title;
        content = fetched.content;
        loaded = True;
    }

    useEffect(lambda {
        loadAll();
        return;
    }, [noteId]);

    async def handleSave(e: FormEvent) {
        e.preventDefault();
        if not noteId {
            return;
        }
        saving = True;
        updated: NoteView | None = None;
        try {
            updated = await update_note(noteId, title, content);
        } except Exception {
            error = "Could not save note.";
            saving = False;
            return;
        }
        saving = False;
        if updated is not None {
            note = updated;
        }
    }

    async def handleDelete {
        if not noteId {
            return;
        }
        try {
            await delete_note(noteId);
        } except Exception {
            error = "Could not delete note.";
            return;
        }
        nav("/notes");
    }

    async def handleLink(e: FormEvent) {
        e.preventDefault();
        if not noteId or not linkTargetId {
            return;
        }
        linking = True;
        try {
            await link_notes(noteId, linkTargetId);
            related = await related_notes(noteId);
        } except Exception {
            error = "Could not link note.";
        }
        linking = False;
        linkTargetId = "";
    }

    async def handleUnlink(targetId: str) {
        if not noteId {
            return;
        }
        try {
            await unlink_notes(noteId, targetId);
            related = await related_notes(noteId);
        } except Exception {
            error = "Could not unlink note.";
        }
    }

    async def handleSummarize {
        if not noteId {
            return;
        }
        summarizing = True;
        try {
            summary = await summarize_note(noteId);
        } except Exception {
            summary = "Could not summarize this note right now.";
        }
        summarizing = False;
    }

    direct = [r for r in related if r.hops == 1];
    indirect = [r for r in related if r.hops > 1];
    directIds = [r.id for r in direct];
    linkable = [n for n in allNotes if n.id != noteId and n.id not in directIds];

    <div>
        <NavBar />
        {if not loaded {
            <p className="container text-muted">Loading...</p>
        } elif note is None {
            <p className="container text-error">{error or "Note not found."}</p>
        } else {
            <main className="container stack">
                <Link to="/notes" className="back-link">← Back to notes</Link>

                {if error { <p className="text-error">{error}</p> }}

                <form className="card stack-sm" onSubmit={handleSave}>
                    <input
                        className="field field-title"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    />
                    <textarea
                        className="field field-lg"
                        value={content}
                        onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                    />
                    <div className="row">
                        <button type="submit" disabled={saving} className="btn">
                            {"Saving..." if saving else "Save"}
                        </button>
                        <button type="button" onClick={handleDelete} className="btn-link">Delete note</button>
                    </div>
                </form>

                <div className="card">
                    <div className="row row-between">
                        <h2 className="subtitle">AI summary</h2>
                        <button onClick={handleSummarize} disabled={summarizing} className="btn btn-ghost">
                            {"Summarizing..." if summarizing else "Summarize"}
                        </button>
                    </div>
                    {if summary { <p className="summary-box">{summary}</p> }}
                </div>

                <div className="card">
                    <h2 className="subtitle">Link to another note</h2>
                    <form className="row" onSubmit={handleLink}>
                        <select
                            className="field"
                            value={linkTargetId}
                            onChange={lambda (e: ChangeEvent) { linkTargetId = e.target.value; }}
                        >
                            <option value="">Choose a note...</option>
                            {for n in linkable {
                                <option key={n.id} value={n.id}>{n.title or "Untitled"}</option>
                            }}
                        </select>
                        <button type="submit" disabled={linking or not linkTargetId} className="btn">Link</button>
                    </form>
                </div>

                <div className="card">
                    <h2 className="subtitle">Related notes</h2>
                    <h3 className="text-sm text-muted">Directly linked</h3>
                    {if len(direct) == 0 { <p className="text-sm text-muted">No direct links yet.</p> }}
                    <ul className="related-list">
                        {for r in direct {
                            <li key={r.id}>
                                <Link to={f"/notes/{r.id}"}>{r.title or "Untitled"}</Link>
                                <button
                                    onClick={lambda (e: MouseEvent) { handleUnlink(r.id); }}
                                    className="btn-link"
                                >Unlink</button>
                            </li>
                        }}
                    </ul>
                    <h3 className="text-sm text-muted">Connected through other notes</h3>
                    {if len(indirect) == 0 { <p className="text-sm text-muted">No indirect connections.</p> }}
                    <ul className="related-list">
                        {for r in indirect {
                            <li key={r.id}>
                                <Link to={f"/notes/{r.id}"}>{r.title or "Untitled"}</Link>
                                <span className="hops">{r.hops} hops away</span>
                            </li>
                        }}
                    </ul>
                </div>
            </main>
        }}
    </div>
}
