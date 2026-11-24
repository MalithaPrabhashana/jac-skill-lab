import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document }

def:pub EditorPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "";

    params = useParams();
    docId: str = params["id"];

    async def loadDoc {
        doc = await get_document(docId);
        if doc {
            title = doc.title;
            text = doc.text;
        } else {
            error = "Document not found";
        }
    }

    async def handleSave {
        ok: bool = await update_document(docId, title, text);
        if ok {
            success = "Saved!";
            error = "";
        } else {
            error = "Failed to save";
            success = "";
        }
    }

    async def handleShare {
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = await share_document(docId, shareUsername);
        if ok {
            success = f"Shared with {shareUsername}!";
            shareUsername = "";
            error = "";
        } else {
            error = "Failed to share";
            success = "";
        }
    }

    async can with [docId] entry {
        await loadDoc();
    }

    <div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        {success and <p style={{"color": "green"}}>{success}</p>}
        <div style={{"marginBottom": "15px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Documents</Link>
        </div>
        {doc and <div>
            <input placeholder="Document title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "fontSize": "18px", "marginBottom": "15px", "fontWeight": "bold"}}/>
            <textarea placeholder="Document text" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "400px", "padding": "8px", "fontSize": "14px", "fontFamily": "monospace", "marginBottom": "15px", "boxSizing": "border-box"}}/>
            <div style={{"display": "flex", "gap": "10px", "marginBottom": "20px"}}>
                <button onClick={lambda { handleSave(); }}
                    style={{"padding": "10px 16px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Save
                </button>
            </div>
            <div style={{"borderTop": "1px solid #ddd", "paddingTop": "20px"}}>
                <h3>Share this document</h3>
                <p style={{"fontSize": "14px", "color": "#666"}}>Share with another user by their username (read-only access)</p>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "fontSize": "14px"}}/>
                    <button onClick={lambda { handleShare(); }}
                        style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px"}}>
                        Share
                    </button>
                </div>
                {doc.shared_with and <p style={{"fontSize": "14px", "color": "#666", "marginTop": "10px"}}>Currently shared with: <strong>{doc.shared_with}</strong></p>}
            </div>
        </div>}
    </div>
}
