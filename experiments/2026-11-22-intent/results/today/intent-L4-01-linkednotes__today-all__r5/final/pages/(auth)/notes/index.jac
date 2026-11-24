import from "@jac/runtime" { useNavigate, Link }
import from ....notes { NoteView, create_note, list_notes, delete_note }
import from ....components.NavBar { NavBar }

def:pub NotesIndexPage -> JsxPage {
    has notes: list[NoteView] = [],
        title: str = "",
        content: str = "",
        creating: bool = False,
        loaded: bool = False,
        error: str = "";

    nav = useNavigate();

    async def loadNotes {
        try {
            notes = await list_notes();
        } except Exception {
            error = "Could not load notes.";
        }
        loaded = True;
    }

    can with entry {
        loadNotes();
    }

    async def handleCreate(e: FormEvent) -> None {
        e.preventDefault();
        if not title.strip() {
            return;
        }
        creating = True;
        created: NoteView | None = None;
        try {
            created = await create_note(title, content);
        } except Exception {
            error = "Could not create note.";
            creating = False;
            return;
        }
        creating = False;
        title = "";
        content = "";
        if created is not None {
            nav(f"/notes/{created.id}");
        }
    }

    async def handleDelete(note_id: str) -> None {
        try {
            await delete_note(note_id);
        } except Exception {
            error = "Could not delete note.";
            return;
        }
        notes = [n for n in notes if n.id != note_id];
    }

    <div>
        <NavBar />
        <main className="container stack">
            <form className="card stack-sm" onSubmit={handleCreate}>
                <h2 className="subtitle">New note</h2>
                <input
                    className="field field-title"
                    placeholder="Title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                />
                <textarea
                    className="field"
                    placeholder="Write your note..."
                    value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                />
                <div className="row">
                    <button type="submit" disabled={creating} className="btn">
                        {"Saving..." if creating else "Add note"}
                    </button>
                </div>
            </form>

            {if error { <p className="text-error">{error}</p> }}

            <div className="stack-sm">
                <h2 className="subtitle">Your notes</h2>
                {if loaded and len(notes) == 0 {
                    <p className="text-muted">No notes yet - add your first one above.</p>
                }}
                {for n in notes {
                    <div key={n.id} className="card note-card">
                        <Link to={f"/notes/{n.id}"} className="note-link">
                            <h3>{n.title or "Untitled"}</h3>
                            <p>{n.content}</p>
                        </Link>
                        <button
                            onClick={lambda (e: MouseEvent) { handleDelete(n.id); }}
                            className="btn-link"
                        >Delete</button>
                    </div>
                }}
            </div>
        </main>
    </div>
}
