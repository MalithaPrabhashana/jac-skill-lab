import from "@jac/runtime" { Link }
import from notes_server { NoteView, list_notes, create_note, ask_notes }

def:pub NotesIndex -> JsxPage {
    has notes: list[NoteView] = [];
    has loading: bool = True;
    has newTitle: str = "";
    has newContent: str = "";
    has creating: bool = False;
    has question: str = "";
    has answer: str = "";
    has asking: bool = False;

    can with entry { loadNotes(); }

    async def loadNotes {
        loading = True;
        notes = await list_notes();
        loading = False;
    }

    async def handleCreate -> None {
        if newTitle.strip() == "" {
            return;
        }
        creating = True;
        await create_note(newTitle.strip(), newContent);
        newTitle = "";
        newContent = "";
        creating = False;
        await loadNotes();
    }

    async def handleAsk -> None {
        if question.strip() == "" {
            return;
        }
        asking = True;
        answer = await ask_notes(question.strip());
        asking = False;
    }

    <div className="notes-page">
        <section className="notes-create">
            <h2>New note</h2>
            <input
                placeholder="Title"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
            />
            <textarea
                placeholder="Write your note..."
                rows={4}
                value={newContent}
                onChange={lambda (e: ChangeEvent) { newContent = e.target.value; }}
            />
            <button className="btn-primary" onClick={handleCreate} disabled={creating}>
                {"Add note" if not creating else "Adding..."}
            </button>
        </section>

        <section className="notes-ask">
            <h2>Ask your notes</h2>
            <input
                placeholder="Ask a question about your notes..."
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button className="btn-primary" onClick={handleAsk} disabled={asking}>
                {"Ask" if not asking else "Thinking..."}
            </button>
            {if answer != "" { <p className="ai-answer">{answer}</p> }}
        </section>

        <section className="notes-list">
            <h2>Your notes</h2>
            {if loading { <p>Loading...</p> }}
            {if not loading and len(notes) == 0 {
                <p className="empty-state">No notes yet - add your first one above.</p>
            }}
            <div className="notes-grid">
                {for n in notes {
                    <Link to={f"/notes/{n.id}"} key={n.id} className="note-card">
                        <h3>{n.title}</h3>
                        <p>{n.snippet}</p>
                        <span className="note-date">{n.updated_at}</span>
                    </Link>
                }}
            </div>
        </section>
    </div>
}
