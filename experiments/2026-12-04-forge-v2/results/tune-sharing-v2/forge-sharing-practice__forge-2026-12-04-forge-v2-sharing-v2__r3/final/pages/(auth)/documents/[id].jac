import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, delete_document, share_document }

def:pub DocumentPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        shareError: str = "";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        doc = await get_document(docId);
        if doc {
            title = doc.title;
            text = doc.text;
        }
    }

    async def save {
        await update_document(docId, title, text);
    }

    async def deleteDoc {
        ok: bool = False;
        ok = await delete_document(docId);
        if ok {
            nav("/");
        }
    }

    async def shareWithUser {
        if not shareUsername.strip() {
            shareError = "Enter a username";
            return;
        }
        result: dict[str, any] = {};
        result = await share_document(docId, shareUsername);
        if result["success"] {
            shareUsername = "";
            shareError = "Shared successfully!";
        } else {
            shareError = "Failed to share";
        }
    }

    <div>
        {doc and <div style={{"padding": "20px", "maxWidth": "900px", "margin": "0 auto"}}>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Documents</Link>
            </div>

            <h2>Edit Document</h2>

            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                <input type="text" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
            </div>

            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Content</label>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "300px", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
            </div>

            <div style={{"marginBottom": "20px", "display": "flex", "gap": "10px"}}>
                <button onClick={lambda { save(); }} style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save</button>
                <button onClick={lambda { deleteDoc(); }} style={{"padding": "10px 20px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
            </div>

            <div style={{"borderTop": "1px solid #eee", "paddingTop": "20px"}}>
                <h3>Share Document</h3>
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "10px"}}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"flex": "1", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                    <button onClick={lambda { shareWithUser(); }} style={{"padding": "8px 16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                </div>
                {shareError and <p style={{"fontSize": "14px", "color": "green" if "successfully" in shareError else "red"}}>{shareError}</p>}
            </div>
        </div>}

        {not doc and <div style={{"padding": "20px"}}>
            <p>Document not found</p>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Documents</Link>
        </div>}
    </div>
}
