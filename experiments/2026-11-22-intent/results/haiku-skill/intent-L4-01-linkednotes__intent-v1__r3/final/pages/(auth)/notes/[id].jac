import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    Note, get_note, update_note, delete_note,
    get_related_notes, link_notes,
    summarize_note, answer_question
}

obj SummarizeResult { has summary: str; }
obj QAResult { has answer: str; }

def:pub NoteDetailPage -> JsxPage {
    has note: Note | None = None;
    has related: list[Note] = [];
    has isEditing: bool = False;
    has editTitle: str = "";
    has editContent: str = "";
    has error: str = "";
    has summary: str = "";
    has loadingSummary: bool = False;
    has qaQuestion: str = "";
    has qaAnswer: str = "";
    has loadingQA: bool = False;
    has linkNoteId: str = "";
    has linkDescription: str = "";
    has loadingLink: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            related = await get_related_notes(noteId);
            related = [n for n in related if jid(n) != noteId];
            editTitle = note.title;
            editContent = note.content;
            summary = "";
            qaAnswer = "";
        }
    }

    async def doSave {
        if not editTitle.strip() or not editContent.strip() {
            error = "Title and content are required";
            return;
        }
        ok: bool = False;
        ok = await update_note(noteId, editTitle, editContent);
        if not ok {
            error = "Failed to update note";
            return;
        }
        isEditing = False;
        await load();
    }

    async def doDelete {
        ok: bool = False;
        ok = await delete_note(noteId);
        if ok {
            nav("/");
        }
    }

    async def doSummarize {
        if note is None { return; }
        loadingSummary = True;
        summary = "";
        sum_result = await summarize_note(note.content);
        summary = sum_result.summary;
        loadingSummary = False;
    }

    async def doAnswer {
        if note is None { return; }
        if not qaQuestion.strip() {
            error = "Please enter a question";
            return;
        }
        loadingQA = True;
        qaAnswer = "";
        notes_text: str = note.title + "\n" + note.content;
        for n in related {
            notes_text = notes_text + "\n\n" + n.title + "\n" + n.content;
        }
        qa_result = await answer_question(qaQuestion, notes_text);
        qaAnswer = qa_result.answer;
        loadingQA = False;
    }

    async def doLink {
        if not linkNoteId.strip() {
            error = "Please select a note to link";
            return;
        }
        loadingLink = True;
        ok: bool = False;
        ok = await link_notes(noteId, linkNoteId, linkDescription);
        if ok {
            linkNoteId = "";
            linkDescription = "";
            await load();
        } else {
            error = "Failed to link notes";
        }
        loadingLink = False;
    }

    if note is None {
        return <div style={dict(padding="20px", textAlign="center")}>Loading...</div>;
    }

    return <div>
        {if not isEditing { <div>
            <div style={dict(display="flex", justifyContent="space-between", alignItems="start", marginBottom="30px")}>
                <div>
                    <h1 style={dict(margin="0 0 10px 0")}>{note.title}</h1>
                    <p style={dict(color="#666", margin="0")}>ID: {noteId}</p>
                </div>
                <div style={dict(display="flex", gap="10px")}>
                    <button onClick={lambda { isEditing = True; }}>Edit</button>
                    <button onClick={lambda { doDelete(); }} style={dict(backgroundColor="#ff4444", color="white", border="none", borderRadius="4px")}>Delete</button>
                </div>
            </div>
            <div style={dict(padding="20px", backgroundColor="#f9f9f9", borderRadius="8px", marginBottom="30px", lineHeight="1.6", whiteSpace="pre-wrap")}>{note.content}</div>
        </div>; } else { <div style={dict(marginBottom="30px")}>
            <input type="text" value={editTitle}
                onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                style={dict(width="100%", padding="10px", fontSize="18px", fontWeight="bold", border="1px solid #ddd", borderRadius="4px", marginBottom="10px", boxSizing="border-box")}/>
            <textarea value={editContent}
                onChange={lambda (e: ChangeEvent) { editContent = e.target.value; }}
                style={dict(width="100%", padding="10px", fontSize="16px", border="1px solid #ddd", borderRadius="4px", minHeight="300px", marginBottom="10px", boxSizing="border-box")}/>
            <div style={dict(display="flex", gap="10px")}>
                <button onClick={lambda { doSave(); }} style={dict(backgroundColor="#007bff", color="white", border="none", borderRadius="4px")}>Save</button>
                <button onClick={lambda { isEditing = False; }} style={dict(backgroundColor="#ddd", border="none", borderRadius="4px")}>Cancel</button>
            </div>
            {error and <p style={dict(color="red", marginTop="10px")}>{error}</p>}
        </div>; }}

        <div style={dict(display="grid", gridTemplateColumns="1fr 1fr", gap="30px")}>
            <div>
                <h2 style={dict(marginBottom="20px")}>AI Features</h2>

                <div style={dict(padding="15px", backgroundColor="#f0f0f0", borderRadius="8px", marginBottom="20px")}>
                    <h3 style={dict(marginTop="0")}>Summarize</h3>
                    <button onClick={lambda { doSummarize(); }}
                        disabled={loadingSummary}
                        style={dict(padding="8px 16px", backgroundColor="#007bff", color="white", border="none", borderRadius="4px", marginBottom="10px")}>
                        {if loadingSummary { "Summarizing..."; } else { "Summarize This Note"; }}
                    </button>
                    {summary and <p style={dict(marginTop="10px", padding="10px", backgroundColor="white", borderRadius="4px", borderLeft="4px solid #007bff")}>{summary}</p>}
                </div>

                <div style={dict(padding="15px", backgroundColor="#f0f0f0", borderRadius="8px")}>
                    <h3 style={dict(marginTop="0")}>Ask a Question</h3>
                    <input type="text" value={qaQuestion}
                        onChange={lambda (e: ChangeEvent) { qaQuestion = e.target.value; }}
                        placeholder="Ask a question about your notes"
                        style={dict(width="100%", padding="8px", fontSize="14px", border="1px solid #ddd", borderRadius="4px", marginBottom="10px", boxSizing="border-box")}/>
                    <button onClick={lambda { doAnswer(); }}
                        disabled={loadingQA}
                        style={dict(width="100%", padding="8px", backgroundColor="#007bff", color="white", border="none", borderRadius="4px", marginBottom="10px")}>
                        {if loadingQA { "Answering..."; } else { "Ask"; }}
                    </button>
                    {qaAnswer and <p style={dict(marginTop="10px", padding="10px", backgroundColor="white", borderRadius="4px", borderLeft="4px solid #007bff")}>{qaAnswer}</p>}
                </div>
            </div>

            <div>
                <h2 style={dict(marginBottom="20px")}>Related Notes</h2>
                {if len(related) == 0 { <p style={dict(color="#666")}>No related notes yet.</p>; } else { <div style={dict(display="flex", flexDirection="column", gap="10px")}>
                    {[<Link key={jid(n)} to={"/notes/" + jid(n)}
                            style={dict(padding="12px", border="1px solid #ddd", borderRadius="4px", backgroundColor="white", textDecoration="none", color="inherit")}>
                            <strong>{n.title}</strong>
                            <p style={dict(margin="5px 0 0 0", color="#666", fontSize="14px", whiteSpace="nowrap", overflow="hidden", textOverflow="ellipsis")}>{n.content}</p>
                        </Link>
                        for n in related]}
                </div>; }}

                <h3 style={dict(marginTop="30px", marginBottom="15px")}>Link to Another Note</h3>
                <input type="text" value={linkNoteId}
                    onChange={lambda (e: ChangeEvent) { linkNoteId = e.target.value; }}
                    placeholder="Paste note ID to link"
                    style={dict(width="100%", padding="8px", fontSize="14px", border="1px solid #ddd", borderRadius="4px", marginBottom="10px", boxSizing="border-box")}/>
                <input type="text" value={linkDescription}
                    onChange={lambda (e: ChangeEvent) { linkDescription = e.target.value; }}
                    placeholder="Description (optional)"
                    style={dict(width="100%", padding="8px", fontSize="14px", border="1px solid #ddd", borderRadius="4px", marginBottom="10px", boxSizing="border-box")}/>
                <button onClick={lambda { doLink(); }}
                    disabled={loadingLink}
                    style={dict(width="100%", padding="8px", backgroundColor="#28a745", color="white", border="none", borderRadius="4px")}>
                    {if loadingLink { "Linking..."; } else { "Create Link"; }}
                </button>
                {error and <p style={dict(color="red", marginTop="10px")}>{error}</p>}
            </div>
        </div>
    </div>;
}
