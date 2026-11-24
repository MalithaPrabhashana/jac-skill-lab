import from "@jac/runtime" { Link, useNavigate, jacIsLoggedIn }
import from store { list_my_documents, add_document, delete_document, GetSharedDocuments, get_current_user }

def:pub DocumentsPage -> JsxPage {
    has my_documents: list[dict[str, any]] = [],
        shared_documents: list[dict[str, any]] = [],
        new_title: str = "",
        error: str = "",
        current_username: str = "";

    nav = useNavigate();

    if not jacIsLoggedIn() {
        nav("/login");
    }

    can with entry { load(); }

    async def load {
        my_docs = await list_my_documents();
        my_documents = [{"id": jid(d), "title": d.title, "content": d.content} for d in my_docs];
        
        user_info = await get_current_user();
        current_username = user_info["username"];
        
        shared_docs = root spawn GetSharedDocuments(username=current_username);
        shared_documents = [{"id": s.doc_id, "title": s.doc_title, "owner": s.owner_username} for s in shared_docs.reports];
    }

    async def create_document {
        if not new_title.strip() {
            error = "Title cannot be empty";
            return;
        }
        created = await add_document(new_title.strip());
        if created is None {
            error = "Failed to create document";
            return;
        }
        new_title = "";
        error = "";
        await load();
    }

    async def remove_document(doc_id: str) {
        if await delete_document(doc_id) {
            await load();
        }
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
        <h1 style={{"marginBottom": "1.5rem"}}>My Documents</h1>
        
        <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "marginBottom": "2rem"}}>
            <div style={{"display": "flex", "gap": "0.5rem"}}>
                <input placeholder="Document title" value={new_title}
                    onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { create_document(); } }}
                    style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px"}}/>
                <button onClick={lambda { create_document(); }}
                    style={{"padding": "0.5rem 1rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>+ New</button>
            </div>
            {error and <p style={{"color": "red", "marginTop": "0.5rem"}}>{error}</p>}
        </div>

        <h2 style={{"marginBottom": "1rem"}}>My Documents</h2>
        {my_documents and my_documents[0] is not None and <div style={{"display": "grid", "gap": "1rem", "marginBottom": "2rem"}}>
            {[
                <div key={doc["id"]} style={{"backgroundColor": "white", "padding": "1rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                    <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div style={{"flex": "1"}}>
                            <Link to={"/editor/" + doc["id"]} style={{"color": "#2196F3", "textDecoration": "none"}}>
                                <h3 style={{"margin": "0 0 0.5rem 0"}}>{doc["title"]}</h3>
                            </Link>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "0.9rem"}}>{doc["content"][:100] if doc["content"] else "No content yet"}</p>
                        </div>
                        <button onClick={lambda { remove_document(doc["id"]); }} style={{"padding": "0.25rem 0.75rem", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "whiteSpace": "nowrap"}}>Delete</button>
                    </div>
                </div>
                for doc in my_documents
            ]}
        </div>}

        {not (my_documents and my_documents[0] is not None) and <div style={{"backgroundColor": "#f9f9f9", "padding": "1rem", "borderRadius": "8px", "textAlign": "center", "color": "#999"}}>
            <p>No documents yet. Create one to get started!</p>
        </div>}

        {shared_documents and shared_documents[0] is not None and <div style={{"marginTop": "2rem"}}>
            <h2 style={{"marginBottom": "1rem"}}>Shared with Me</h2>
            <div style={{"display": "grid", "gap": "1rem"}}>
                {[
                    <div key={doc["id"]} style={{"backgroundColor": "white", "padding": "1rem", "borderRadius": "8px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "opacity": "0.8"}}>
                        <div>
                            <h3 style={{"margin": "0 0 0.5rem 0"}}>{doc["title"]}</h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "0.9rem"}}>by {doc["owner"]}</p>
                            <p style={{"margin": "0.5rem 0 0 0", "color": "#999", "fontSize": "0.85rem"}}>📖 Read-only</p>
                        </div>
                    </div>
                    for doc in shared_documents
                ]}
            </div>
        </div>}
    </div>
}
