import from notes_data { NoteSummaryView, list_notes, create_note }
import from "@jac/runtime" { Link, useNavigate }

def:pub NotesListPage -> JsxPage {
    has allNotes: list[NoteSummaryView] = [],
        loading: bool = True,
        newTitle: str = "",
        newContent: str = "",
        creating: bool = False,
        error: str = "";

    nav = useNavigate();

    async def loadNotes {
        loading = True;
        allNotes = await list_notes();
        loading = False;
    }

    can with entry {
        loadNotes();
    }

    async def handleCreate -> None {
        if not newTitle.strip() {
            error = "Give the note a title.";
            return;
        }
        creating = True;
        error = "";
        created = await create_note(newTitle, newContent);
        newTitle = "";
        newContent = "";
        creating = False;
        nav(f"/notes/{created.id}");
    }

    <div className="page">
        <h1>Your notes</h1>
        <div className="new-note-card">
            <input
                placeholder="Title"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
            />
            <textarea
                placeholder="Write a note..."
                value={newContent}
                onChange={lambda (e: ChangeEvent) { newContent = e.target.value; }}
            />
            {if error {
                <p className="error-text">{error}</p>
            }}
            <button onClick={handleCreate} disabled={creating}>
                {"Creating..." if creating else "New note"}
            </button>
        </div>

        {if loading {
            <p className="empty-state">Loading notes...</p>
        }}
        {if not loading and len(allNotes) == 0 {
            <p className="empty-state">No notes yet - create your first one above.</p>
        }}
        {if not loading and len(allNotes) > 0 {
            <ul className="notes-list">
                {for n in allNotes {
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>
                            <strong>{n.title or "Untitled"}</strong>
                            <span className="snippet">{n.snippet}</span>
                            <span className="meta">{n.link_count} linked note{"s" if n.link_count != 1 else ""}</span>
                        </Link>
                    </li>
                }}
            </ul>
        }}
    </div>
}
