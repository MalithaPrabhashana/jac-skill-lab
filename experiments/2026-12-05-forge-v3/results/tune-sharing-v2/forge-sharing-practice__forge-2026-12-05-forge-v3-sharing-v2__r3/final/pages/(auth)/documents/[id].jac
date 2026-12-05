import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, delete_document, share_document }

def:pub DocumentPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "",
        isSaving: bool = False,
        isDeleting: bool = False,
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isSharing: bool = False,
        isOwnDocument: bool = False;

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        doc = await get_document(docId);
        if doc is not None {
            title = doc.title;
            text = doc.text;
            isOwnDocument = True;
        }
    }

    async def save {
        if not title.strip() {
            return;
        }
        isSaving = True;
        ok: bool = False;
        ok = await update_document(docId, title, text);
        isSaving = False;
        if ok and doc is not None {
            doc.title = title;
            doc.text = text;
        }
    }

    async def delete {
        if not confirm("Delete this document? This cannot be undone.") { return; }
        isDeleting = True;
        ok: bool = False;
        ok = await delete_document(docId);
        isDeleting = False;
        if ok {
            nav("/");
        }
    }

    async def share {
        if not shareUsername.strip() {
            shareError = "Username required";
            return;
        }
        isSharing = True;
        shareError = "";
        shareSuccess = "";
        ok: bool = False;
        ok = await share_document(docId, shareUsername);
        isSharing = False;
        if ok {
            shareSuccess = "Document shared with " + shareUsername;
            shareUsername = "";
        } else {
            shareError = "Failed to share. User not found or already shared.";
        }
    }

    if doc is None {
        return <div style={{ padding: "20px" }}>
            <Link to="/">← Back</Link>
            <p>Document not found</p>
        </div>;
    }

    <div style={{ padding: "20px", maxWidth: "900px" }}>
        <Link to="/" style={{ textDecoration: "none", color: "#0066cc" }}>← Back</Link>

        <div style={{ marginTop: "20px", marginBottom: "20px" }}>
            <input type="text" placeholder="Document title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ width: "100%", padding: "10px", fontSize: "20px", fontWeight: "bold", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", marginBottom: "10px" }}/>
            <textarea placeholder="Document content" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ width: "100%", padding: "10px", fontSize: "14px", fontFamily: "monospace", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "400px" }}/>
            <div style={{ marginTop: "10px", display: "flex", gap: "10px" }}>
                <button onClick={lambda { save(); }} disabled={isSaving}
                    style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px" }}>
                    {"Saving..." if isSaving else "Save Changes"}
                </button>
                <button onClick={lambda { delete(); }} disabled={isDeleting}
                    style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#d32f2f", color: "white", border: "none", borderRadius: "4px" }}>
                    {"Deleting..." if isDeleting else "Delete"}
                </button>
            </div>
        </div>

        {isOwnDocument and <div style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#f9f9f9", marginTop: "20px" }}>
            <h3>Share This Document</h3>
            <p style={{ fontSize: "12px", color: "#666", margin: "10px 0" }}>Share with another user by their username. They'll be able to read (but not edit) this document.</p>
            <div style={{ display: "flex", gap: "10px", alignItems: "center" }}>
                <input type="text" placeholder="Username to share with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; shareError = ""; shareSuccess = ""; }}
                    style={{ flex: 1, padding: "8px", fontSize: "14px", border: "1px solid #ddd", borderRadius: "4px" }}/>
                <button onClick={lambda { share(); }} disabled={isSharing}
                    style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>
                    {"Sharing..." if isSharing else "Share"}
                </button>
            </div>
            {shareError and <p style={{ color: "red", marginTop: "10px", fontSize: "12px" }}>{shareError}</p>}
            {shareSuccess and <p style={{ color: "green", marginTop: "10px", fontSize: "12px" }}>{shareSuccess}</p>}
        </div>}
    </div>
}
