import from "@jac/runtime" { Link, useParams, useNavigate, useLocation }
import from main {
    get_note, update_note, delete_note, get_links, link_notes, unlink_notes,
    get_related_notes, summarize_note, answer_about_note,
    SummaryResult, AnswerResult, Note
}

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        title: str = "",
        content: str = "",
        isEditing: bool = False,
        linkedNotes: list[tuple[Note, str]] = [],
        relatedNotes: list[Note] = [],
        linkToId: str = "",
        linkDesc: str = "",
        linkError: str = "",
        summary: SummaryResult | None = None,
        isSummarizing: bool = False,
        question: str = "",
        answer: AnswerResult | None = None,
        isAsking: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            title = note.title;
            content = note.content;
            linkedNotes = await get_links(noteId);
            relatedNotes = await get_related_notes(noteId);
        }
        isEditing = False;
        linkToId = "";
        linkDesc = "";
        linkError = "";
        summary = None;
        question = "";
        answer = None;
    }

    async def saveNote {
        updated: Note | None = None;
        updated = await update_note(noteId, title, content);
        if updated is not None {
            await load();
        }
    }

    async def deleteNote {
        ok: bool = False;
        ok = await delete_note(noteId);
        if ok { nav("/"); }
    }

    async def linkNote {
        if not linkToId.strip() {
            linkError = "Enter a note ID";
            return;
        }
        ok: bool = False;
        ok = await link_notes(noteId, linkToId, linkDesc);
        if not ok {
            linkError = "Failed to link notes";
            return;
        }
        linkError = "";
        linkToId = "";
        linkDesc = "";
        await load();
    }

    async def unlinkNote(targetId: str) {
        await unlink_notes(noteId, targetId);
        await load();
    }

    async def doSummarize {
        isSummarizing = True;
        if note is not None {
            summary = await summarize_note(note.title, note.content);
        }
        isSummarizing = False;
    }

    async def askQuestion {
        if not question.strip() {
            answer = None;
            return;
        }
        isAsking = True;
        if note is not None {
            answer = await answer_about_note(note.title, note.content, question);
        }
        isAsking = False;
    }

    <div>
        {note is None and <p>Note not found</p>}
        {note is not None and <div>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Notes</Link>
            <div style={{"marginTop": "20px", "marginBottom": "30px", "padding": "15px", "border": "1px solid #ddd", "borderRadius": "5px"}}>
                {isEditing and <div>
                    <input placeholder="Title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "fontSize": "24px", "boxSizing": "border-box"}}/>
                    <textarea placeholder="Content" value={content}
                        onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "minHeight": "200px", "boxSizing": "border-box"}}/>
                    <div style={{"marginTop": "10px"}}>
                        <button onClick={lambda { saveNote(); }} style={{"marginRight": "10px", "padding": "8px 15px"}}>Save</button>
                        <button onClick={lambda { load(); }} style={{"padding": "8px 15px"}}>Cancel</button>
                    </div>
                </div>}
                {not isEditing and <div>
                    <h1>{note.title}</h1>
                    <p style={{"whiteSpace": "preWrap", "lineHeight": "1.6"}}>{note.content}</p>
                    <div style={{"marginTop": "10px"}}>
                        <button onClick={lambda { isEditing = True; }} style={{"marginRight": "10px", "padding": "8px 15px"}}>Edit</button>
                        <button onClick={lambda { deleteNote(); }} style={{"padding": "8px 15px", "backgroundColor": "#ff6b6b", "color": "white"}}>Delete</button>
                    </div>
                </div>}
            </div>

            <div style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #e9ecef", "borderRadius": "5px", "backgroundColor": "#f8f9fa"}}>
                <h3>🤖 AI Tools</h3>
                <div style={{"marginBottom": "15px"}}>
                    <button onClick={lambda { doSummarize(); }} disabled={isSummarizing} style={{"padding": "8px 15px"}}>
                        {"Summarizing..." if isSummarizing else "Summarize Note"}
                    </button>
                    {summary is not None and <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "3px"}}>
                        <strong>Summary:</strong>
                        <p>{summary.summary}</p>
                        <strong>Key Points:</strong>
                        <ul>
                            {[<li key={str(i)}>{summary.key_points[i]}</li> for i in range(len(summary.key_points))]}
                        </ul>
                    </div>}
                </div>
                <div>
                    <input placeholder="Ask a question about this note" value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
                    <button onClick={lambda { askQuestion(); }} disabled={isAsking} style={{"padding": "8px 15px"}}>
                        {"Thinking..." if isAsking else "Ask"}
                    </button>
                    {answer is not None and <div style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "3px"}}>
                        <strong>Answer:</strong>
                        <p>{answer.answer}</p>
                        <small style={{"color": "#666"}}>Confidence: {answer.confidence}</small>
                    </div>}
                </div>
            </div>

            <div style={{"marginBottom": "30px", "padding": "15px", "border": "1px solid #e9ecef", "borderRadius": "5px", "backgroundColor": "#f8f9fa"}}>
                <h3>🔗 Linked Notes</h3>
                {len(linkedNotes) == 0 and <p>No linked notes. Create a link below.</p>}
                {len(linkedNotes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(item[0])} style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "3px"}}>
                            <Link to={"/notes/" + jid(item[0])} style={{"textDecoration": "none", "color": "#0066cc"}}>
                                <strong>{item[0].title}</strong>
                            </Link>
                            {item[1] and <p style={{"margin": "5px 0", "fontSize": "12px", "color": "#666"}}>"{item[1]}"</p>}
                            <button onClick={lambda { unlinkNote(jid(item[0])); }} style={{"fontSize": "12px", "padding": "3px 8px"}}>Remove Link</button>
                        </li>
                        for item in linkedNotes
                    ]}
                </ul>}
                <div style={{"marginTop": "15px", "paddingTop": "15px", "borderTop": "1px solid #dee2e6"}}>
                    <input placeholder="Note ID to link" value={linkToId}
                        onChange={lambda (e: ChangeEvent) { linkToId = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "fontSize": "12px"}}/>
                    <input placeholder="Link description (optional)" value={linkDesc}
                        onChange={lambda (e: ChangeEvent) { linkDesc = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "fontSize": "12px"}}/>
                    <button onClick={lambda { linkNote(); }} style={{"padding": "8px 15px", "fontSize": "12px"}}>Create Link</button>
                    {linkError and <p style={{"color": "red", "fontSize": "12px", "marginTop": "5px"}}>{linkError}</p>}
                </div>
            </div>

            <div style={{"padding": "15px", "border": "1px solid #e9ecef", "borderRadius": "5px", "backgroundColor": "#f8f9fa"}}>
                <h3>📌 Related Notes</h3>
                {len(relatedNotes) == 0 and <p>No related notes through connections.</p>}
                {len(relatedNotes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(n)} style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "3px"}}>
                            <Link to={"/notes/" + jid(n)} style={{"textDecoration": "none", "color": "#0066cc"}}>
                                <strong>{n.title}</strong>
                            </Link>
                            <p style={{"margin": "5px 0", "color": "#666", "fontSize": "14px"}}>{n.content[:80]}...</p>
                        </li>
                        for n in relatedNotes
                    ]}
                </ul>}
            </div>
        </div>}
    </div>
}
