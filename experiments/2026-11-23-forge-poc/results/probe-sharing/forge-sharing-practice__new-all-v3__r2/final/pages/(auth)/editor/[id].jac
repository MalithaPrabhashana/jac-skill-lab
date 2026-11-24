import from "@jac/runtime" { Link, useParams, useNavigate, jacIsLoggedIn }
import from store { get_document, update_document, share_document, get_current_user }

def:pub EditorPage -> JsxPage {
    has document_exists: bool = False,
        title: str = "",
        content: str = "",
        share_username: str = "",
        share_error: str = "",
        save_success: bool = False,
        current_username: str = "";

    params = useParams();
    doc_id: str = params["id"];
    nav = useNavigate();

    if not jacIsLoggedIn() {
        nav("/login");
    }

    can with [doc_id] entry { 
        load(); 
        get_user();
    }

    async def get_user {
        user_info = await get_current_user();
        current_username = user_info["username"];
    }

    async def load {
        doc = await get_document(doc_id);
        if doc is None {
            nav("/");
            return;
        }
        document_exists = True;
        title = doc.title;
        content = doc.content;
    }

    async def save {
        if not title.strip() {
            return;
        }
        ok = await update_document(doc_id, title.strip(), content);
        if ok {
            save_success = True;
            await load();
        }
    }

    async def share {
        if not share_username.strip() {
            share_error = "Username cannot be empty";
            return;
        }
        ok = await share_document(doc_id, share_username.strip(), title, content, current_username);
        if ok {
            share_error = "";
            share_username = "";
        } else {
            share_error = "Failed to share document";
        }
    }

    <div>
        {document_exists and <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "2rem"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "1.5rem"}}>
                <Link to="/" style={{"color": "#2196F3", "textDecoration": "none"}}>← Back</Link>
                <div>
                    {save_success and <span style={{"color": "#4CAF50", "marginRight": "1rem"}}>✓ Saved</span>}
                    <button onClick={lambda { save(); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Save Changes</button>
                </div>
            </div>

            <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "1.5rem"}}>
                <input type="text" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"width": "100%", "fontSize": "1.5rem", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "marginBottom": "1rem", "boxSizing": "border-box"}}
                    placeholder="Document title"/>
                <textarea value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                    style={{"width": "100%", "minHeight": "400px", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "monospace", "boxSizing": "border-box"}}
                    placeholder="Document content"/>
            </div>

            <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                <h3 style={{"marginTop": "0"}}>Share Document</h3>
                <p style={{"fontSize": "0.9rem", "color": "#666"}}>Share this document with another user so they can view it.</p>
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <input placeholder="Enter username" value={share_username}
                        onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
                        style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                    <button onClick={lambda { share(); }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#FF9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                </div>
                {share_error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{share_error}</p>}
            </div>
        </div>}

        {not document_exists and <div style={{"textAlign": "center", "padding": "2rem"}}>Loading...</div>}
    </div>
}
