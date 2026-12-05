import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isSaving: bool = False;

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        document = await get_document(docId);
        if document is not None {
            title = document.title;
            text = document.text;
        }
        shareError = "";
        shareSuccess = "";
    }

    async def save {
        if not title.strip() {
            return;
        }
        isSaving = True;
        success: bool = False;
        success = await update_document(docId, title, text);
        isSaving = False;
        if success and document is not None {
            document.title = title;
            document.text = text;
        }
    }

    async def share {
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        shareError = "";
        shareSuccess = "";
        success: bool = False;
        success = await share_document(docId, shareUsername);
        if not success {
            shareError = "Failed to share. User not found?";
            return;
        }
        shareSuccess = "Document shared with " + shareUsername + "!";
        shareUsername = "";
    }

    <div>
        <Link to="/" style={{ color: "#2196F3", textDecoration: "none", marginBottom: "1rem", display: "inline-block" }}>← Back to documents</Link>

        {document is not None and <div>
            <div style={{ marginBottom: "2rem", padding: "1.5rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
                <input placeholder="Document title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ width: "100%", fontSize: "1.5rem", fontWeight: "bold", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", marginBottom: "1rem" }}/>
                <textarea placeholder="Document text" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ width: "100%", minHeight: "400px", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontFamily: "monospace", marginBottom: "1rem" }}/>
                <button onClick={lambda { save(); }} disabled={isSaving}
                    style={{ padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>{isSaving and "Saving..." or "Save"}</button>
            </div>

            <div style={{ padding: "1.5rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
                <h2 style={{ marginTop: 0 }}>Share Document</h2>
                <p style={{ color: "#666" }}>Share this document with another user by entering their username.</p>
                <div style={{ display: "flex", gap: "1rem", marginBottom: "1rem" }}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { share(); } }}
                        style={{ flex: 1, padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px" }}/>
                    <button onClick={lambda { share(); }}
                        style={{ padding: "0.75rem 1.5rem", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>Share</button>
                </div>
                {shareError and <p style={{ color: "#d32f2f", margin: 0 }}>{shareError}</p>}
                {shareSuccess and <p style={{ color: "#4CAF50", margin: 0 }}>{shareSuccess}</p>}
            </div>
        </div>}

        {document is None and <p>Document not found</p>}
    </div>
}
