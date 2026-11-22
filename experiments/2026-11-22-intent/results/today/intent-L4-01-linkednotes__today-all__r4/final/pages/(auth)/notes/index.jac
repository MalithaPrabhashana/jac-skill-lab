import from "@jac/runtime" { Link, useNavigate }
import from store { NoteSummary, list_notes, create_note }

def:pub NotesIndex -> JsxPage {
    has notes_list: list[NoteSummary] = [], loading: bool = True,
        creating: bool = False, newTitle: str = "";

    nav = useNavigate();

    async def loadNotes {
        loading = True;
        notes_list = await list_notes();
        loading = False;
    }

    can with entry {
        loadNotes();
    }

    async def handleCreate {
        creating = True;
        created = await create_note(newTitle, "");
        creating = False;
        newTitle = "";
        nav(f"/notes/{created.id}");
    }

    <div className="stack">
        <h1 className="page-title">Your notes</h1>
        <div className="row">
            <input className="input" placeholder="New note title..." value={newTitle}
                   onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }} />
            <button className="btn btn-primary" disabled={creating} onClick={handleCreate}>
                {"Creating..." if creating else "New note"}
            </button>
        </div>
        {if loading {
            <p className="muted">Loading...</p>
        } elif len(notes_list) == 0 {
            <p className="muted">No notes yet. Create your first one above.</p>
        } else {
            <ul className="plain">
                {for n in notes_list {
                    <li key={n.id} className="note-item">
                        <Link to={f"/notes/{n.id}"} className="note-item-title">{n.title}</Link>
                        <p className="muted small">{n.snippet}</p>
                        <p className="muted small">Updated {n.updated_at}</p>
                    </li>
                }}
            </ul>
        }}
    </div>
}
