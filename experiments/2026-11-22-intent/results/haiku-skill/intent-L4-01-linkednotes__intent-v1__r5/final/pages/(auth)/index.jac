import from "@jac/runtime" { Link }
import from store { Note, list_notes, create_note, delete_note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        content: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry {
        load();
    }

    async def load {
        notes = await list_notes();
        notes = sorted(notes, key=lambda (n: Note) { return -n.created_at; });
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not title.strip() or not content.strip() {
            error = "Title and content are required";
            return;
        }

        note: Note | None = None;
        note = await create_note(title, content);
        if note is None {
            error = "Failed to create note";
            return;
        }

        title = "";
        content = "";
        showForm = False;
        await load();
    }

    async def removeNote(note_id: str) {
        ok: bool = False;
        ok = await delete_note(note_id);
        if ok { await load(); }
    }

    <div className="notes-container">
        <div className="notes-sidebar">
            <h2>Notes</h2>
            {not showForm and <button
                className="btn btn-success new-note-btn"
                onClick={lambda { showForm = True; }}
            >+ New Note</button>}

            {showForm and <form onSubmit={addNote} className="note-form">
                <input
                    className="form-input"
                    placeholder="Title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                />
                <textarea
                    className="form-textarea"
                    placeholder="Content"
                    value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                />
                {error and <p className="error">{error}</p>}
                <div className="form-buttons">
                    <button
                        type="submit"
                        className="btn btn-success"
                    >Save</button>
                    <button
                        type="button"
                        className="btn btn-secondary"
                        onClick={lambda { showForm = False; title = ""; content = ""; error = ""; }}
                    >Cancel</button>
                </div>
            </form>}

            <div className="notes-list">
                {[
                    <Link
                        key={jid(n)}
                        to={f"/notes/{jid(n)}"}
                        className="note-item"
                    >
                        <div className="note-title">{n.title}</div>
                        <div className="note-preview">{n.content}</div>
                    </Link>
                    for n in notes
                ]}
            </div>
        </div>

        <div className="notes-main">
            <p>Select a note to view details and explore connections.</p>
        </div>

        <style>{"""
            .notes-container { display: grid; grid-template-columns: 1fr 2fr; gap: 2rem; }
            .notes-sidebar { }
            .notes-sidebar h2 { margin-top: 0; }
            .new-note-btn { width: 100%; margin-bottom: 1rem; }
            .note-form { background: white; padding: 1rem; border-radius: 8px; margin-bottom: 1rem; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
            .form-input, .form-textarea { width: 100%; padding: 0.5rem; border: 1px solid #ccc; border-radius: 4px; font-size: 1rem; margin-bottom: 0.5rem; box-sizing: border-box; }
            .form-textarea { min-height: 100px; }
            .form-buttons { display: flex; gap: 0.5rem; }
            .form-buttons .btn { flex: 1; }
            .notes-list { display: flex; flex-direction: column; gap: 0.5rem; }
            .note-item { display: block; padding: 1rem; background: white; border-radius: 8px; text-decoration: none; color: #333; border-left: 4px solid #2196F3; transition: transform 0.2s; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .note-item:hover { transform: translateX(4px); }
            .note-title { font-weight: bold; }
            .note-preview { font-size: 0.9rem; color: #666; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
            .notes-main { padding: 1rem; background: white; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
            .error { color: red; margin: 0.5rem 0; }
            .btn { padding: 0.75rem; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; font-weight: bold; }
            .btn-success { background: #4CAF50; }
            .btn-success:hover { background: #45a049; }
            .btn-secondary { background: #999; }
            .btn-secondary:hover { background: #888; }
            @media (max-width: 768px) { .notes-container { grid-template-columns: 1fr; } }
        """}</style>
    </div>
}
