import from "@jac/runtime" { Link, useNavigate }
import from store { Document, add_document, list_documents, delete_document, get_shared_docs }

def:pub HomePage -> JsxPage {
    has docs: list[Document] = [],
        sharedDocs: list[Document] = [],
        currentUser: str = "",
        newTitle: str = "",
        error: str = "";

    nav = useNavigate();

    async def loadDocs {
        docs = await list_documents();
        sharedDocs = await get_shared_docs(currentUser);
    }

    async def handleDelete(docId: str) {
        await delete_document(docId);
        await loadDocs();
    }

    async def handleCreate {
        if not newTitle.strip() {
            error = "Title cannot be empty";
            return;
        }
        made = await add_document(newTitle, "");
        newTitle = "";
        error = "";
        nav(f"/editor/{jid(made)}");
    }

    async can with entry {
        currentUser = "user";
        await loadDocs();
    }

    <div>
        <div style={{"marginBottom": "30px"}}>
            <h2>Your Documents</h2>
            <div style={{"display": "flex", "gap": "10px", "marginBottom": "15px"}}>
                <input placeholder="New document title" value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; error = ""; }}
                    onKeyDown={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" {
                            handleCreate();
                        }
                    }}
                    style={{"flex": "1", "padding": "8px", "fontSize": "16px"}}/>
                <button onClick={lambda { handleCreate(); }}
                    style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Create
                </button>
            </div>
            {error and <p style={{"color": "red"}}>{error}</p>}
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(doc)} style={{"padding": "10px", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <div>
                            <Link to={f"/editor/{jid(doc)}"} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "16px"}}>
                                {doc.title or "(untitled)"}
                            </Link>
                        </div>
                        <button onClick={lambda { handleDelete(jid(doc)); }}
                            style={{"padding": "4px 8px", "cursor": "pointer", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "14px"}}>
                            Delete
                        </button>
                    </li>
                    for doc in docs
                ]}
            </ul>
            {len(docs) == 0 and <p style={{"color": "#666"}}>No documents yet. Create one to get started!</p>}
        </div>

        {len(sharedDocs) > 0 and <div>
            <h2>Shared with You</h2>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(doc)} style={{"padding": "10px", "borderBottom": "1px solid #eee"}}>
                        <Link to={f"/view/{jid(doc)}"} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "16px"}}>
                            {doc.title or "(untitled)"} (by {doc.owner_id})
                        </Link>
                    </li>
                    for doc in sharedDocs
                ]}
            </ul>
        </div>}
    </div>
}
