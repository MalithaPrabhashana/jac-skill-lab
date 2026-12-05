import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document }

def:pub DocPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "";

    params = useParams();
    docId: str = params["id"];

    can with [docId] entry { load(); }

    async def load {
        doc = await get_document(docId);
        if doc is not None {
            title = doc.title;
            text = doc.text;
        }
    }

    async def save {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        ok: bool = False;
        ok = await update_document(docId, title, text);
        if not ok {
            error = "Failed to save document";
            return;
        }
        success = "Document saved!";
        error = "";
        await load();
    }

    async def share {
        if not shareUsername.strip() {
            error = "Username is required";
            return;
        }
        ok: bool = False;
        ok = await share_document(docId, shareUsername);
        if not ok {
            error = f"Failed to share with {shareUsername}";
            return;
        }
        success = f"Document shared with {shareUsername}!";
        shareUsername = "";
        error = "";
    }

    <div>
        <Link to="/" style={{"color": "#2196F3", "textDecoration": "none", "marginBottom": "1rem", "display": "block"}}>
            ← Back to Documents
        </Link>

        {doc and <div>
            <input value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                placeholder="Document title"
                style={{"fontSize": "1.5rem", "fontWeight": "bold", "width": "100%", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px", "marginBottom": "1rem", "boxSizing": "border-box"}}/>

            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Document content"
                style={{"width": "100%", "height": "400px", "padding": "0.75rem", "border": "1px solid #ccc", "borderRadius": "4px", "marginBottom": "1rem", "fontFamily": "monospace", "boxSizing": "border-box"}}/>

            <div style={{"display": "flex", "gap": "1rem", "marginBottom": "2rem"}}>
                <button id="save-doc-btn" onClick={lambda { save(); }}
                    style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "1rem"}}>
                    Save
                </button>
            </div>

            {error and <div style={{"marginBottom": "1rem", "padding": "0.75rem", "borderRadius": "4px", "backgroundColor": "#ffebee"}}>
                <p style={{"color": "#d32f2f", "margin": "0"}}>{error}</p>
            </div>}
            {success and <div style={{"marginBottom": "1rem", "padding": "0.75rem", "borderRadius": "4px", "backgroundColor": "#e8f5e9"}}>
                <p style={{"color": "#4CAF50", "margin": "0"}}>{success}</p>
            </div>}

            <div style={{"backgroundColor": "#f5f5f5", "padding": "1.5rem", "borderRadius": "8px"}}>
                <h3>Share Document</h3>
                <p style={{"color": "#666", "fontSize": "0.9rem"}}>Share this specific document with another user</p>
                <div style={{"display": "flex", "gap": "1rem"}}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                    <button onClick={lambda { share(); }}
                        style={{"padding": "0.5rem 1.5rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                        Share
                    </button>
                </div>
            </div>
        </div>}
    </div>
}
