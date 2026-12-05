import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, delete_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        message: str = "",
        isSaving: bool = False,
        msgColor: str = "red";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }
    can with [message] entry { msgColor = "green" if message.startswith("Shared") or message.startswith("Saved") else "red"; }

    async def load {
        document = await get_document(docId);
        if document {
            title = document.title;
            text = document.text;
        }
    }

    async def save {
        isSaving = True;
        ok: bool = False;
        ok = await update_document(docId, title, text);
        isSaving = False;
        if ok {
            message = "Saved!";
        } else {
            message = "Failed to save";
        }
    }

    async def deleteDoc {
        if confirm("Are you sure you want to delete this document?") {
            ok: bool = False;
            ok = await delete_document(docId);
            if ok {
                nav("/");
            }
        }
    }

    async def shareDoc {
        if not shareUsername.strip() {
            message = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_document(docId, shareUsername);
        if ok {
            message = f"Shared with {shareUsername}!";
            shareUsername = "";
        } else {
            message = "Failed to share document";
        }
    }

    <>
        {<div>
                <div style={{ marginBottom: "20px" }}>
                    <Link to="/" style={{ textDecoration: "none", color: "#0066cc" }}>← Back to Documents</Link>
                </div>

                <input placeholder="Document title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{ width: "100%", padding: "10px", marginBottom: "10px", boxSizing: "border-box", fontSize: "16px", fontWeight: "bold" }}/>

                <textarea placeholder="Start typing..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ width: "100%", minHeight: "400px", padding: "10px", marginBottom: "15px", boxSizing: "border-box", fontSize: "14px", fontFamily: "monospace" }}/>

                <div style={{ display: "flex", gap: "10px", marginBottom: "20px" }}>
                    <button onClick={lambda { save(); }} style={{ padding: "10px 20px", cursor: "pointer", fontSize: "14px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px" }} disabled={isSaving}>
                        {"Saving..." if isSaving else "Save"}
                    </button>
                    <button onClick={lambda { deleteDoc(); }} style={{ padding: "10px 20px", cursor: "pointer", fontSize: "14px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px" }}>
                        Delete
                    </button>
                </div>

                {message and <p style={{ color: msgColor, marginBottom: "15px" }}>{message}</p>}

                <div style={{ padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
                    <h3 style={{ marginTop: 0 }}>Share this document</h3>
                    <p style={{ fontSize: "13px", color: "#666" }}>Enter a username to share this document. They will be able to read it.</p>
                    <div style={{ display: "flex", gap: "10px" }}>
                        <input placeholder="Username" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { shareDoc(); } }}
                            style={{ flex: 1, padding: "10px", fontSize: "14px", boxSizing: "border-box" }}/>
                        <button onClick={lambda { shareDoc(); }} style={{ padding: "10px 20px", cursor: "pointer", fontSize: "14px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px" }}>
                            Share
                        </button>
                    </div>
                </div>
            </div> if document else <div>
                <Link to="/" style={{ textDecoration: "none", color: "#0066cc" }}>← Back to Documents</Link>
                <p>Document not found.</p>
            </div>
        }
    </>
}
