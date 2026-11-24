import from "@jac/runtime" { Link }
import from notes.store { NoteSummaryView, list_notes, create_note }
import from components.NavBar { NavBar }

def:pub NotesIndex -> JsxPage {
    has notes: list[NoteSummaryView] = [],
        loaded: bool = False,
        title: str = "",
        creating: bool = False;

    can with entry {
        loadNotes();
    }

    async def loadNotes -> None;
    async def handleCreate(e: any) -> None;

    <div>
        <NavBar />
        <div className="page">
            <div className="page-header">
                <h1>Your notes</h1>
            </div>

            <form className="row" onSubmit={handleCreate} style={{"marginTop": "14px"}}>
                <input
                    value={title}
                    placeholder="New note title"
                    onChange={lambda (e: any) { title = e.target.value; }}
                    style={{"flex": "1"}}
                />
                <button type="submit" className="btn-primary" disabled={creating}>
                    {"Creating..." if creating else "New note"}
                </button>
            </form>

            {if not loaded {
                <p className="muted">Loading notes...</p>
            } elif len(notes) == 0 {
                <div className="empty-state">
                    You don't have any notes yet. Create your first one above.
                </div>
            } else {
                <div className="note-list">
                    {for n in notes {
                        <Link key={n.id} to={f"/notes/{n.id}"} className="note-row">
                            <div className="note-row-title">{n.title}</div>
                            <div className="muted">Updated {n.updated_at}</div>
                        </Link>
                    }}
                </div>
            }}
        </div>
    </div>
}
