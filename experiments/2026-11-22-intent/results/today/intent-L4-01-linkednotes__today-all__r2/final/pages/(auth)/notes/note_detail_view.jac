import from "@jac/runtime" { Link, useNavigate }
import from notes_server {
    NoteDetail, NoteFull, NoteView,
    get_note, update_note, delete_note,
    link_notes, unlink_notes, search_notes, summarize_note,
}

def:pub NoteDetailView(id: str) -> JsxElement {
    has loading: bool = True;
    has notFound: bool = False;
    has detail: NoteDetail | None = None;
    has title: str = "";
    has content: str = "";
    has saving: bool = False;
    has saved: bool = False;
    has summary: str = "";
    has summarizing: bool = False;
    has linkQuery: str = "";
    has linkResults: list[NoteView] = [];
    has searching: bool = False;

    nav = useNavigate();

    can with entry { loadNote(); }

    async def loadNote -> None {
        loading = True;
        notFound = False;
        d: NoteDetail | None = None;
        d = await get_note(id);
        loading = False;
        if d is None {
            notFound = True;
            return;
        }
        detail = d;
        title = d.note.title;
        content = d.note.content;
    }

    async def handleSave {
        saving = True;
        saved = False;
        updated: NoteFull | None = None;
        updated = await update_note(id, title, content);
        saving = False;
        if updated is not None {
            saved = True;
            await loadNote();
        }
    }

    async def handleDelete {
        await delete_note(id);
        nav("/notes");
    }

    async def handleSummarize {
        summarizing = True;
        summary = await summarize_note(id);
        summarizing = False;
    }

    async def handleSearch {
        searching = True;
        linkResults = await search_notes(linkQuery, id);
        searching = False;
    }

    async def handleLink(targetId: str) {
        await link_notes(id, targetId);
        linkQuery = "";
        linkResults = [];
        await loadNote();
    }

    async def handleUnlink(targetId: str) {
        await unlink_notes(id, targetId);
        await loadNote();
    }

    if loading {
        return <p className="loading">Loading note...</p>;
    }
    if notFound or detail is None {
        return <div>
            <p>Note not found.</p>
            <Link to="/notes">Back to notes</Link>
        </div>;
    }

    <div className="note-detail">
        <Link to="/notes" className="back-link">← All notes</Link>

        <div className="note-edit">
            <input
                className="note-title-input"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; saved = False; }}
            />
            <textarea
                className="note-content-input"
                rows={10}
                value={content}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; saved = False; }}
            />
            <div className="note-edit-actions">
                <button className="btn-primary" onClick={handleSave} disabled={saving}>
                    {"Save" if not saving else "Saving..."}
                </button>
                {if saved { <span className="saved-flag">Saved</span> }}
                <button className="btn-danger" onClick={handleDelete}>Delete</button>
            </div>
        </div>

        <section className="note-ai">
            <button onClick={handleSummarize} disabled={summarizing}>
                {"Summarize with AI" if not summarizing else "Summarizing..."}
            </button>
            {if summary != "" { <p className="ai-summary">{summary}</p> }}
        </section>

        <section className="note-links">
            <h3>Linked notes</h3>
            {if len(detail.direct) == 0 { <p className="empty-state">No linked notes yet.</p> }}
            <ul className="related-list">
                {for n in detail.direct {
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                        <button className="link-button" onClick={lambda { handleUnlink(n.id); }}>Unlink</button>
                    </li>
                }}
            </ul>

            <div className="link-search">
                <input
                    placeholder="Search notes to link..."
                    value={linkQuery}
                    onChange={lambda (e: ChangeEvent) { linkQuery = e.target.value; }}
                />
                <button onClick={handleSearch} disabled={searching}>Search</button>
            </div>

            {if len(linkResults) > 0 {
                <ul className="related-list">
                    {for n in linkResults {
                        <li key={n.id}>
                            <span>{n.title}</span>
                            <button className="link-button" onClick={lambda { handleLink(n.id); }}>Link</button>
                        </li>
                    }}
                </ul>
            }}
        </section>

        <section className="note-related">
            <h3>Related through other notes</h3>
            {if len(detail.indirect) == 0 { <p className="empty-state">No indirect connections.</p> }}
            <ul className="related-list">
                {for n in detail.indirect {
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                    </li>
                }}
            </ul>
        </section>
    </div>
}
