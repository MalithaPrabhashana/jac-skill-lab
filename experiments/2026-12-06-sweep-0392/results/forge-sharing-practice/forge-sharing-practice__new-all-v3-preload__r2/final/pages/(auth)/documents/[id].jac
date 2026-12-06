import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, delete_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None;
    has title: str = "";
    has text: str = "";
    has shareUsername: str = "";
    has error: str = "";
    has success: str = "";
    has isLoading: bool = True;

    params = useParams();
    docId: str = params["id"];

    can with [docId] entry { load(); }

    async def load {
        isLoading = True;
        doc: Document | None = None;
        doc = await get_document(docId);
        if doc is None {
            error = "Document not found";
            isLoading = False;
            return;
        }
        document = doc;
        title = doc.title;
        text = doc.text;
        error = "";
        success = "";
        isLoading = False;
    }

    async def handleSave {
        updated: bool = False;
        updated = await update_document(docId, title, text);
        if not updated {
            error = "Failed to save";
            return;
        }
        error = "";
        success = "Document saved!";
        setTimeout(lambda { success = ""; }, 3000);
    }

    async def handleDelete {
        if not confirm("Are you sure you want to delete this document?") {
            return;
        }
        deleted: bool = False;
        deleted = await delete_document(docId);
        if not deleted {
            error = "Failed to delete";
            return;
        }
    }

    async def handleShare {
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        shared: bool = False;
        shared = await share_document("current_user", docId, title, text, shareUsername);
        if not shared {
            error = "Failed to share";
            return;
        }
        error = "";
        success = "Document shared with " + shareUsername + "!";
        shareUsername = "";
        setTimeout(lambda { success = ""; }, 3000);
    }

    <div>
        {<div style={{"maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
            <p>Loading...</p>
        </div> if isLoading else <div style={{"maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/" style={{"color": "#2196F3", "textDecoration": "none", "marginRight": "10px"}}>← Back to Documents</Link>
            </div>
            {<div style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)", "marginBottom": "20px"}}>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                    <input value={title} onChange={lambda (e: ChangeEvent) { title = e.target.value; }} style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "boxSizing": "border-box"}} />
                </div>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Content</label>
                    <textarea value={text} onChange={lambda (e: ChangeEvent) { text = e.target.value; }} style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "minHeight": "300px"}} />
                </div>
                {error and <p style={{"color": "red"}}>{error}</p>}
                {success and <p style={{"color": "green"}}>{success}</p>}
                <div style={{"display": "flex", "gap": "10px", "marginBottom": "20px"}}>
                    <button onClick={lambda { handleSave(); }} style={{"padding": "10px 20px", "backgroundColor": "#4CAF50", "color": "white", "border": "none"}}>Save</button>
                    <button onClick={lambda { handleDelete(); }} style={{"padding": "10px 20px", "backgroundColor": "#f44336", "color": "white", "border": "none"}}>Delete</button>
                </div>
                <div style={{"borderTop": "1px solid #ddd", "paddingTop": "20px"}}>
                    <h3>Share this document</h3>
                    <div style={{"display": "flex", "gap": "10px"}}>
                        <input placeholder="Username to share with" value={shareUsername} onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }} style={{"flex": "1", "padding": "10px", "border": "1px solid #ddd"}} />
                        <button onClick={lambda { handleShare(); }} style={{"padding": "10px 20px", "backgroundColor": "#2196F3", "color": "white", "border": "none"}}>Share</button>
                    </div>
                </div>
            </div> if document is not None else <div style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px"}}>
                <p style={{"color": "red"}}>{error}</p>
                <Link to="/" style={{"color": "#2196F3"}}>← Back</Link>
            </div>}
        </div>}
    </div>
}