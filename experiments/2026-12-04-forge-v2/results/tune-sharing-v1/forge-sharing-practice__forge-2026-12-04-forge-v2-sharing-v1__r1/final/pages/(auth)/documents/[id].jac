import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document, unshare_document, ListSharedWith }

def:pub DocumentEditorPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        sharedWith: list[str] = [],
        error: str = "",
        success: str = "",
        isSaving: bool = False,
        user: str = "";

    params = useParams();
    docId: str = params["id"];
    can with entry { user = localStorage.getItem("username") or ""; }

    can with [docId] entry { load(); }

    async def load {
        document = await get_document(docId, user);
        if document is not None {
            title = document.title;
            text = document.text;
            res = root spawn ListSharedWith(doc_id=docId, owner_username=user);
            sharedWith = res.reports;
        }
        error = "";
        success = "";
    }

    async def saveDocument {
        if not title.strip() {
            error = "Title cannot be empty";
            return;
        }
        isSaving = True;
        ok: bool = False;
        ok = await update_document(docId, title.strip(), text, user);
        isSaving = False;
        if not ok {
            error = "Failed to save";
            return;
        }
        error = "";
        success = "Saved!";
        setTimeout(lambda { success = ""; }, 2000);
    }

    async def shareDoc(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await share_document(docId, shareUsername.strip(), user, title, text);
        if not ok {
            error = "Failed to share";
            return;
        }
        error = "";
        success = "Shared!";
        sharedWith.append(shareUsername.strip());
        shareUsername = "";
        setTimeout(lambda { success = ""; }, 2000);
    }

    async def unshareDoc(username: str) {
        ok: bool = False;
        ok = await unshare_document(docId, username, user);
        if ok {
            sharedWith = [u for u in sharedWith if u != username];
        }
    }

    <div>
        {document is not None and <div>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/">← Back to Documents</Link>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Document title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "padding": "10px", "fontSize": "18px", "fontWeight": "bold", "boxSizing": "border-box"}}
                    disabled={isSaving}/>
            </div>
            <div style={{"marginBottom": "15px"}}>
                <textarea placeholder="Start typing..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "300px", "padding": "10px", "fontSize": "16px", "fontFamily": "monospace", "boxSizing": "border-box"}}
                    disabled={isSaving}/>
            </div>
            <button onClick={lambda { saveDocument(); }}
                style={{"padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "cursor": "pointer", "borderRadius": "4px"}}
                disabled={isSaving}>
                Save
            </button>
            {success and <p style={{"color": "green", "marginTop": "10px"}}>{success}</p>}
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}

            <div style={{"marginTop": "30px", "borderTop": "1px solid #ccc", "paddingTop": "20px"}}>
                <h2>Share this document</h2>
                <form onSubmit={shareDoc} style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                    <input placeholder="Username to share with" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{"padding": "10px", "fontSize": "16px"}}/>
                    <button type="submit" style={{"padding": "10px 20px"}}>Share</button>
                </form>
                {sharedWith and len(sharedWith) > 0 and <div>
                    <p>Shared with:</p>
                    <ul>
                        {[
                            <li key={u} style={{"marginBottom": "5px"}}>
                                {u}
                                <button onClick={lambda { unshareDoc(u); }}
                                    style={{"marginLeft": "10px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "padding": "2px 8px", "cursor": "pointer", "borderRadius": "3px", "fontSize": "12px"}}>
                                    Remove
                                </button>
                            </li>
                            for u in sharedWith
                        ]}
                    </ul>
                </div>}
            </div>
        </div>}
        {document is None and <p>Document not found.</p>}
    </div>
}
