import from "@jac/runtime" { Link, useParams, useNavigate }
import from store.notes { get_note, get_related_notes, update_note, delete_note, list_notes, link_notes }
import from store.ai { summarize_note, answer_about_notes }

def:pub NotePage -> JsxPage {
    has note: any = None,
        relatedNotes: list[tuple[str, str]] = [],
        allNotes: list[tuple[str, str]] = [],
        isEditing: bool = False,
        editTitle: str = "",
        editText: str = "",
        linkingTo: str = "",
        summary: str = "",
        summaryLoading: bool = False,
        question: str = "",
        answer: str = "",
        qaLoading: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            editTitle = note.title;
            editText = note.text;
            rawRelated: list[any] = await get_related_notes(noteId);
            relatedNotes = [(jid(n), n.title) for n in rawRelated];
            rawAll: list[any] = await list_notes();
            allNotes = [
                (jid(n), n.title) for n in rawAll
                if jid(n) != noteId and jid(n) not in [r[0] for r in relatedNotes]
            ];
        }
        summary = "";
        answer = "";
        question = "";
    }

    async def saveEdit {
        ok: bool = False;
        ok = await update_note(noteId, editTitle, editText);
        if ok {
            isEditing = False;
            await load();
        }
    }

    async def cancelEdit {
        isEditing = False;
        editTitle = note.title;
        editText = note.text;
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def doSummarize {
        summaryLoading = True;
        summary = "";
        result: str = "";
        result = await summarize_note(note.text);
        summary = result;
        summaryLoading = False;
    }

    async def doAnswer {
        qaLoading = True;
        answer = "";
        context: str = note.text;
        for (_id, _title) in relatedNotes {
            related: any = await get_note(_id);
            if related is not None {
                context = context + "\n\n---\n\n" + related.text;
            }
        }
        result: str = "";
        result = await answer_about_notes(question, context);
        answer = result;
        qaLoading = False;
    }

    async def doLink {
        ok: bool = False;
        ok = await link_notes(noteId, linkingTo);
        if ok {
            linkingTo = "";
            await load();
        }
    }

    <div>
        {note and <div>
            <div style={dict[str, str]({"marginBottom": "20px"})}>
                <Link to="/" style={dict[str, str]({"color": "#2196F3", "textDecoration": "none"})}>&larr; Back</Link>
            </div>

            <div style={dict[str, str]({"display": "grid", "gridTemplateColumns": "2fr 1fr", "gap": "30px"})}>
                <div>
                    {not isEditing and <div>
                        <h2>{note.title}</h2>
                        <p style={dict[str, str]({"whiteSpace": "pre-wrap", "color": "#666"})}>{note.text}</p>
                        <button onClick={lambda { isEditing = True; }} style={dict[str, str]({"marginRight": "10px"})}>Edit</button>
                        <button onClick={lambda { remove(); }} style={dict[str, str]({"background": "#f44336", "color": "white"})}>Delete</button>
                    </div>}

                    {isEditing and <div>
                        <input placeholder="Title" value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={dict[str, str]({"width": "100%", "marginBottom": "10px", "padding": "10px"})}/>
                        <textarea placeholder="Text" value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={dict[str, str]({"width": "100%", "minHeight": "300px", "marginBottom": "10px", "padding": "10px"})}/>
                        <button onClick={lambda { saveEdit(); }} style={dict[str, str]({"marginRight": "10px", "background": "#4CAF50", "color": "white"})}>Save</button>
                        <button onClick={lambda { cancelEdit(); }}>Cancel</button>
                    </div>}

                    <div style={dict[str, str]({"marginTop": "20px", "padding": "15px", "background": "#f9f9f9", "borderRadius": "4px"})}>
                        <h3>AI Tools</h3>
                        <div style={dict[str, str]({"marginBottom": "15px"})}>
                            <button onClick={lambda { doSummarize(); }} style={dict[str, str]({"marginBottom": "10px"})}>
                                {summaryLoading and "Summarizing..." or "Summarize"}
                            </button>
                            {summary and <p style={dict[str, str]({"fontStyle": "italic", "marginTop": "10px"})}><strong>Summary:</strong> {summary}</p>}
                        </div>
                        <div>
                            <input placeholder="Ask..." value={question}
                                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                                style={dict[str, str]({"width": "100%", "marginBottom": "10px", "padding": "8px"})}/>
                            <button onClick={lambda { doAnswer(); }}>
                                {qaLoading and "Answering..." or "Ask"}
                            </button>
                            {answer and <p style={dict[str, str]({"marginTop": "10px"})}><strong>Answer:</strong> {answer}</p>}
                        </div>
                    </div>
                </div>

                <div style={dict[str, str]({"borderLeft": "2px solid #ddd", "paddingLeft": "20px"})}>
                    <h3>Related Notes</h3>
                    {relatedNotes and <ul style={dict[str, str]({"listStyle": "none", "padding": "0"})}>
                        {[
                            <li key={rel_id} style={dict[str, str]({"marginBottom": "10px"})}>
                                <Link to={"/notes/" + rel_id} style={dict[str, str]({"color": "#2196F3"})}>{rel_title}</Link>
                            </li>
                            for (rel_id, rel_title) in relatedNotes
                        ]}
                    </ul>}
                    {not relatedNotes and <p style={dict[str, str]({"color": "#999"})}>No related notes.</p>}

                    {allNotes and <div style={dict[str, str]({"marginTop": "20px"})}>
                        <h4>Link to Notes</h4>
                        <select value={linkingTo}
                            onChange={lambda (e: ChangeEvent) { linkingTo = e.target.value; }}
                            style={dict[str, str]({"width": "100%", "marginBottom": "10px"})}>
                            <option value="">Select...</option>
                            {[
                                <option key={other_id} value={other_id}>{other_title}</option>
                                for (other_id, other_title) in allNotes
                            ]}
                        </select>
                        <button onClick={lambda { doLink(); }} style={dict[str, str]({"width": "100%"})}>Link</button>
                    </div>}
                </div>
            </div>
        </div>}
        {not note and <p>Note not found.</p>}
    </div>
}
