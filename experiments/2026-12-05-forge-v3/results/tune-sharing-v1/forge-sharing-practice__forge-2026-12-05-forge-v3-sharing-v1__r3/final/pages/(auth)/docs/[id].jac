import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_doc, update_doc, share_doc, get_shared_doc, DocInfo }

def:pub DocPage -> JsxPage {
    has doc: DocInfo | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        isDirty: bool = False;

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        d: DocInfo | None = None;
        d = await get_doc(docId);
        if d is None {
            d = await get_shared_doc(docId);
        }
        if d is None {
            error = "Document not found";
            return;
        }
        doc = d;
        title = d.title;
        text = d.text;
        isDirty = False;
        error = "";
        success = "";
    }

    async def save {
        if doc is None { return; }
        success_bool: bool = False;
        success_bool = await update_doc(docId, title, text);
        if success_bool {
            doc.title = title;
            doc.text = text;
            isDirty = False;
            success = "Document saved";
            setTimeout(lambda { success = ""; }, 2000);
        } else {
            error = "Failed to save";
        }
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if doc is None or not doc.is_owner { return; }

        result: bool = False;
        result = await share_doc(docId, shareUsername);
        if result {
            success = "Document shared with " + shareUsername;
            shareUsername = "";
            setTimeout(lambda { success = ""; }, 2000);
        } else {
            error = "User not found or sharing failed";
        }
    }

    <div>
        {doc is None and <div>
            <Link to="/">Back</Link>
            <p style={{"marginTop": "20px", "color": "#cc0000"}}>{error or "Loading..."}</p>
        </div> or <div>
            <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>Back</Link>

            {doc and doc.is_owner and <div style={{"marginTop": "20px"}}>
                <div style={{"marginBottom": "20px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Title</label>
                    <input value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; isDirty = True; }}
                        style={{"width": "100%", "padding": "10px", "fontSize": "14px", "boxSizing": "border-box"}}/>
                </div>

                <div style={{"marginBottom": "20px"}}>
                    <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "bold"}}>Content</label>
                    <textarea value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; isDirty = True; }}
                        style={{"width": "100%", "minHeight": "300px", "padding": "10px", "fontSize": "14px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                </div>

                <button onClick={lambda { save(); }}
                        style={{"padding": "10px 20px", "backgroundColor": not isDirty and "#cccccc" or "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": not isDirty and "default" or "pointer", "marginBottom": "20px"}}>
                    {isDirty and "Save Changes" or "Saved"}
                </button>

                {success and <p style={{"color": "#28a745", "marginBottom": "20px"}}>{success}</p>}
                {error and <p style={{"color": "#cc0000", "marginBottom": "20px"}}>{error}</p>}

                <div style={{"borderTop": "1px solid #ccc", "paddingTop": "20px"}}>
                    <h3>Share with another user</h3>
                    <form onSubmit={doShare} style={{"display": "flex", "gap": "10px"}}>
                        <input placeholder="Username" value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            style={{"flex": "1", "padding": "10px", "fontSize": "14px"}}/>
                        <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#17a2b8", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Share
                        </button>
                    </form>
                </div>
            </div>}

            {doc and not doc.is_owner and <div style={{"marginTop": "20px"}}>
                <div style={{"backgroundColor": "#f8f9fa", "padding": "20px", "borderRadius": "8px"}}>
                    <h2>{title}</h2>
                    <div style={{"marginTop": "20px", "minHeight": "300px", "padding": "15px", "backgroundColor": "white", "borderRadius": "4px", "fontFamily": "monospace", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>
                        {text}
                    </div>
                    <p style={{"marginTop": "20px", "color": "#666", "fontSize": "14px"}}>
                        This document is shared with you read-only.
                    </p>
                </div>
            </div>}
        </div>}
    </div>
}
