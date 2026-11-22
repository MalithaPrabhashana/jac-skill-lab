import from "@jac/runtime" { Link, useParams }
import from store {
    Note, get_note, get_related_notes, link_notes, unlink_notes, delete_note, list_notes
}
import from ai { summarize_note, answer_question }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        related: list[Note] = [],
        availableNotes: list[Note] = [],
        summary: str = "",
        question: str = "",
        answer: str = "",
        showSummary: bool = False,
        showQA: bool = False,
        loadingAI: bool = False,
        linkedNoteId: str = "",
        error: str = "";

    params = useParams();
    noteId: str = params["id"];

    can with [noteId] entry {
        load();
    }

    async def load {
        note = await get_note(noteId);
        related = await get_related_notes(noteId);
        allNotes: list[Note] = [];
        allNotes = await list_notes();
        availableNotes = [n for n in allNotes if jid(n) != noteId and jid(n) not in [jid(r) for r in related]];
    }

    async def doSummarize {
        if note is None { return; }
        loadingAI = True;
        summary = "";
        error = "";
        summary = await summarize_note(note.content);
        loadingAI = False;
    }

    async def doAnswer {
        if note is None {
            error = "Note not found";
            return;
        }
        if not question.strip() {
            error = "Please enter a question";
            return;
        }

        loadingAI = True;
        answer = "";
        error = "";

        relatedContent: str = note.content;
        for r in related {
            relatedContent = relatedContent + "\n\n---\n\n" + r.title + ":\n" + r.content;
        }

        answer = await answer_question(note.content, relatedContent, question);
        loadingAI = False;
    }

    async def linkNote {
        if not linkedNoteId.strip() {
            error = "Please select a note to link";
            return;
        }
        ok: bool = False;
        ok = await link_notes(noteId, linkedNoteId);
        if ok {
            linkedNoteId = "";
            await load();
        } else {
            error = "Failed to link notes";
        }
    }

    async def unlinkNote(relatedId: str) {
        ok: bool = False;
        ok = await unlink_notes(noteId, relatedId);
        if ok { await load(); }
    }

    async def deleteThis {
        ok: bool = False;
        ok = await delete_note(noteId);
        if ok { window.location.href = "/"; }
    }

    <div className="note-page">
        {note and <div className="note-content">
            <div className="note-header">
                <div>
                    <Link to="/" className="back-link">← Back</Link>
                    <h1>{note.title}</h1>
                </div>
                <button className="btn btn-danger" onClick={lambda { deleteThis(); }}>Delete</button>
            </div>

            <div className="note-meta">
                Created: {note.created_at}
            </div>

            <div className="note-body">
                {note.content}
            </div>

            <div className="ai-features">
                <h3>AI Features</h3>

                <button
                    className="btn btn-purple"
                    onClick={lambda { showSummary = not showSummary; summary = ""; }}
                >
                    {showSummary and "Hide Summary" or "Summarize"}
                </button>

                <button
                    className="btn btn-orange"
                    onClick={lambda { showQA = not showQA; answer = ""; question = ""; }}
                >
                    {showQA and "Hide Q&A" or "Ask Question"}
                </button>

                {showSummary and <div className="ai-panel">
                    <p className="ai-status">
                        {summary and summary or (loadingAI and "Summarizing..." or "")}
                    </p>
                    {not summary and not loadingAI and <button
                        className="btn btn-purple"
                        onClick={lambda { doSummarize(); }}
                    >Generate Summary</button>}
                </div>}

                {showQA and <div className="ai-panel">
                    <input
                        className="form-input"
                        placeholder="Ask a question about this note..."
                        value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                    />
                    <button
                        className="btn btn-orange"
                        onClick={lambda { doAnswer(); }}
                        disabled={loadingAI}
                    >
                        {loadingAI and "Thinking..." or "Answer"}
                    </button>
                    {answer and <div className="ai-answer">
                        <p>{answer}</p>
                    </div>}
                </div>}

                {error and <p className="error">{error}</p>}
            </div>
        </div>}

        <div className="note-sidebar">
            <div className="sidebar-panel">
                <h3>Related Notes</h3>
                {len(related) == 0 and <p className="muted">No related notes yet.</p>}
                <div className="related-list">
                    {[
                        <div key={jid(r)} className="related-item">
                            <Link to={f"/notes/{jid(r)}"} className="related-title">{r.title}</Link>
                            <button
                                className="btn btn-small btn-danger"
                                onClick={lambda { unlinkNote(jid(r)); }}
                            >Unlink</button>
                        </div>
                        for r in related
                    ]}
                </div>
            </div>

            {len(availableNotes) > 0 and <div className="sidebar-panel">
                <h3>Link Note</h3>
                <select
                    className="form-select"
                    value={linkedNoteId}
                    onChange={lambda (e: ChangeEvent) { linkedNoteId = e.target.value; }}
                >
                    <option value="">Select a note...</option>
                    {[
                        <option key={jid(n)} value={jid(n)}>{n.title}</option>
                        for n in availableNotes
                    ]}
                </select>
                <button
                    className="btn btn-primary"
                    onClick={lambda { linkNote(); }}
                >Link</button>
            </div>}
        </div>

        <style>{"""
            .note-page { display: grid; grid-template-columns: 2fr 1fr; gap: 2rem; }
            .note-content { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
            .note-header { display: flex; justify-content: space-between; align-items: start; margin-bottom: 1rem; }
            .note-header h1 { margin: 0.5rem 0 0; font-size: 2rem; }
            .back-link { color: #2196F3; text-decoration: none; margin-bottom: 0.5rem; display: inline-block; }
            .back-link:hover { text-decoration: underline; }
            .note-meta { color: #666; font-size: 0.9rem; margin-bottom: 1.5rem; }
            .note-body { white-space: pre-wrap; line-height: 1.6; margin-bottom: 2rem; padding: 1rem; background: #f9f9f9; border-radius: 4px; }
            .ai-features { border-top: 1px solid #ddd; padding-top: 2rem; }
            .ai-features h3 { margin-top: 0; }
            .ai-panel { background: #f0f0f0; padding: 1rem; border-radius: 4px; margin-top: 1rem; }
            .ai-status { margin-top: 0; color: #666; }
            .ai-answer { margin-top: 1rem; padding: 1rem; background: white; border-radius: 4px; border-left: 4px solid #FF9800; }
            .ai-answer p { margin: 0; white-space: pre-wrap; }
            .note-sidebar { }
            .sidebar-panel { background: white; padding: 1.5rem; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); margin-bottom: 1.5rem; }
            .sidebar-panel h3 { margin-top: 0; }
            .muted { color: #666; }
            .related-list { display: flex; flex-direction: column; gap: 0.75rem; }
            .related-item { padding: 0.75rem; background: #f9f9f9; border-radius: 4px; display: flex; justify-content: space-between; align-items: start; gap: 0.5rem; }
            .related-title { color: #2196F3; text-decoration: none; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
            .related-title:hover { text-decoration: underline; }
            .form-select { width: 100%; padding: 0.5rem; border: 1px solid #ccc; border-radius: 4px; font-size: 1rem; margin-bottom: 0.5rem; box-sizing: border-box; }
            .form-input { width: 100%; padding: 0.5rem; border: 1px solid #ccc; border-radius: 4px; font-size: 1rem; margin-bottom: 0.5rem; box-sizing: border-box; }
            .btn { padding: 0.75rem; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; font-weight: bold; }
            .btn:disabled { opacity: 0.6; cursor: not-allowed; }
            .btn-small { padding: 0.25rem 0.5rem; font-size: 0.8rem; white-space: nowrap; }
            .btn-primary { background: #2196F3; width: 100%; }
            .btn-primary:hover { background: #0b7dda; }
            .btn-purple { background: #9C27B0; margin-right: 0.5rem; margin-bottom: 1rem; }
            .btn-purple:hover { background: #7b1fa2; }
            .btn-orange { background: #FF9800; margin-bottom: 1rem; }
            .btn-orange:hover { background: #e68900; }
            .btn-danger { background: #f44336; }
            .btn-danger:hover { background: #da190b; }
            .error { color: red; margin-top: 1rem; }
            @media (max-width: 768px) { .note-page { grid-template-columns: 1fr; } }
        """}</style>
    </div>
}
