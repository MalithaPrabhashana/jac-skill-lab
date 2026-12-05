import from "@jac/runtime" { Link, useNavigate }
import from store { Document, list_documents, add_document, delete_document, get_shared_documents }

def:pub DocsPage -> JsxPage {
    has docs: list[Document] = [],
        sharedDocs: list[dict[str, str]] = [],
        newTitle: str = "",
        error: str = "",
        success: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        docs = await list_documents();
        sharedDocs = await get_shared_documents();
    }

    async def createNew {
        if not newTitle.strip() {
            error = "Title is required";
            return;
        }
        made: Document | None = None;
        made = await add_document(newTitle, "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        success = "Document created!";
        newTitle = "";
        error = "";
        await load();
        nav(f"/docs/{jid(made)}");
    }

    async def deleteDoc(id: str) {
        if confirm("Delete this document?") {
            await delete_document(id);
            await load();
        }
    }

    <div>
        <h2>My Documents</h2>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "1.5rem", "borderRadius": "8px", "marginBottom": "2rem"}}>
            <h3>Create New Document</h3>
            <div style={{"display": "flex", "gap": "1rem"}}>
                <input placeholder="Document title" value={newTitle} id="doc-title-input"
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{"flex": "1", "padding": "0.5rem", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
                <button id="create-doc-btn" onClick={lambda { createNew(); }}
                    style={{"padding": "0.5rem 1.5rem", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                    Create
                </button>
            </div>
            {error and <p style={{"color": "#d32f2f", "marginTop": "0.5rem"}}>{error}</p>}
            {success and <p style={{"color": "#4CAF50", "marginTop": "0.5rem"}}>{success}</p>}
        </div>

        {len(docs) > 0 and <div style={{"marginBottom": "2rem"}}>
            <h3>Your Documents</h3>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(d)} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "0.75rem", "borderBottom": "1px solid #eee"}}>
                        <Link to={f"/docs/{jid(d)}"} style={{"color": "#2196F3", "textDecoration": "none", "fontWeight": "bold", "flex": "1"}}>
                            {d.title}
                        </Link>
                        <button onClick={lambda { deleteDoc(jid(d)); }}
                            style={{"padding": "0.25rem 0.75rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"}}>
                            Delete
                        </button>
                    </li>
                    for d in docs
                ]}
            </ul>
        </div>}

        {len(sharedDocs) > 0 and <div>
            <h3>Documents Shared with Me</h3>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={d["id"]} style={{"padding": "0.75rem", "borderBottom": "1px solid #eee"}}>
                        <Link to={f"/docs/{d['id']}"} style={{"color": "#2196F3", "textDecoration": "none"}}>
                            {d["title"]} <span style={{"color": "#999", "fontSize": "0.9rem"}}>by {d["owner"]}</span>
                        </Link>
                    </li>
                    for d in sharedDocs
                ]}
            </ul>
        </div>}
    </div>
}
