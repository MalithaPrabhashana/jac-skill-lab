import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_document, update_document, delete_document, share_document, get_current_username }

def:pub DocumentPage -> JsxPage {
    has document: any = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        shareError: str = "",
        shareSuccess: str = "",
        isOwner: bool = False,
        currentUsername: str = "";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry {
        loadAll();
    }

    async def loadAll {
        currentUsername = await get_current_username();
        await load();
    }

    async def load {
        doc = await get_document(docId);
        if doc is None {
            nav("/");
            return;
        }
        document = doc;
        title = document.title;
        text = document.text;
        isOwner = (document.owner == currentUsername);
    }

    async def save {
        if not title.strip() {
            return;
        }
        ok: bool = False;
        ok = await update_document(docId, title, text);
        if not ok {
            nav("/");
        }
    }

    async def deleteDoc {
        if not confirm("Are you sure you want to delete this document?") {
            return;
        }
        ok: bool = False;
        ok = await delete_document(docId);
        nav("/");
    }

    async def shareDoc {
        if not shareUsername.strip() {
            return;
        }
        shareError = "";
        shareSuccess = "";
        ok: bool = False;
        ok = await share_document(docId, shareUsername);
        if ok {
            shareSuccess = f"Document shared with {shareUsername}";
            shareUsername = "";
        } else {
            shareError = "Failed to share document";
        }
    }

    <div>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to documents</Link>
        {document and <>
            <div style={{"marginTop": "20px", "marginBottom": "20px"}}>
                <input placeholder="Document title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    disabled={not isOwner}
                    style={{"fontSize": "24px", "fontWeight": "bold", "width": "100%", "padding": "10px", "border": isOwner and "1px solid #ccc" or "none", "borderRadius": "4px", "boxSizing": "border-box", "marginBottom": "10px", "opacity": isOwner and "1" or "0.7", "background": isOwner and "white" or "transparent"}}/>
                {document.owner and <p style={{"margin": "0", "color": "#999", "fontSize": "14px"}}>Owner: {document.owner}</p>}
            </div>

            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={not isOwner}
                placeholder="Document content..."
                style={{"width": "100%", "minHeight": "400px", "padding": "15px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "monospace", "fontSize": "14px", "opacity": isOwner and "1" or "0.7", "background": isOwner and "white" or "#f5f5f5"}}/>

            {isOwner and <>
                <div style={{"marginTop": "20px", "display": "flex", "gap": "10px"}}>
                    <button onClick={lambda { save(); }}
                        style={{"padding": "10px 20px", "background": "#00aa00", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        💾 Save
                    </button>
                    <button onClick={lambda { deleteDoc(); }}
                        style={{"padding": "10px 20px", "background": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        🗑️ Delete
                    </button>
                </div>

                <div style={{"marginTop": "30px", "padding": "20px", "background": "#f5f5f5", "borderRadius": "8px"}}>
                    <h3 style={{"marginTop": "0"}}>Share Document</h3>
                    <p style={{"color": "#666", "marginTop": "0"}}>Share this document with another user by entering their username.</p>
                    <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                        <input placeholder="Username to share with" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { shareDoc(); } }}
                            style={{"flex": "1", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "14px"}}/>
                        <button onClick={lambda { shareDoc(); }}
                            style={{"padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Share
                        </button>
                    </div>
                    {shareError and <p style={{"color": "#c00", "margin": "0", "padding": "10px", "background": "#fee", "borderRadius": "4px"}}>{shareError}</p>}
                    {shareSuccess and <p style={{"color": "#0a0", "margin": "0", "padding": "10px", "background": "#efe", "borderRadius": "4px"}}>{shareSuccess}</p>}
                    {len(document.shared_with) > 0 and <>
                        <p style={{"marginTop": "15px", "marginBottom": "10px", "fontWeight": "bold"}}>Shared with:</p>
                        <ul style={{"margin": "0", "paddingLeft": "20px"}}>
                            {[
                                <li key={username} style={{"marginBottom": "5px"}}>{username}</li>
                                for username in document.shared_with
                            ]}
                        </ul>
                    </>}
                </div>
            </>}
        </>}
    </div>
}
