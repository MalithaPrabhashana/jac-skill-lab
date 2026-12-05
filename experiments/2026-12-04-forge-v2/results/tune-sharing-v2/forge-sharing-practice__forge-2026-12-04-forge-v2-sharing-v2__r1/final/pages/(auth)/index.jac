import from "@jac/runtime" { Link, useNavigate }
import from store { add_document, ListOwnDocuments, get_all_shared, ensure_user_profile, get_current_username }

def:pub DocumentsPage -> JsxPage {
    has ownDocuments: list[dict[str, any]] = [],
        sharedDocuments: list[dict[str, any]] = [],
        newDocTitle: str = "",
        currentUsername: str = "";

    can with entry {
        loadUser();
    }

    async def loadUser {
        currentUsername = await get_current_username();
        await load();
    }

    async def load {
        res = root spawn ListOwnDocuments();
        ownDocuments = res.reports;
        sharedDocuments = await get_all_shared(currentUsername);
    }

    async def createDocument {
        if not newDocTitle.strip() {
            return;
        }
        await add_document(newDocTitle);
        newDocTitle = "";
        await load();
    }

    <div>
        <div style={{"marginBottom": "30px", "padding": "20px", "background": "#f5f5f5", "borderRadius": "8px"}}>
            <h2 style={{"marginTop": "0"}}>Create New Document</h2>
            <div style={{"display": "flex", "gap": "10px"}}>
                <input placeholder="Document title" value={newDocTitle}
                    onChange={lambda (e: ChangeEvent) { newDocTitle = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { createDocument(); } }}
                    style={{"flex": "1", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "14px"}}/>
                <button onClick={lambda { createDocument(); }}
                    style={{"padding": "10px 20px", "background": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Create
                </button>
            </div>
        </div>

        <h2>My Documents</h2>
        {len(ownDocuments) == 0 and <p style={{"color": "#666"}}>No documents yet. Create one above!</p>}
        <div style={{"display": "grid", "gap": "15px", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))"}}>
            {[
                <Link key={doc["id"]} to={f"/document/{doc['id']}"} style={{"textDecoration": "none"}}>
                    <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "background": "white", "cursor": "pointer", "transition": "all 0.2s", "hover": {"boxShadow": "0 4px 12px rgba(0,0,0,0.1)"}}}>
                        <h3 style={{"margin": "0 0 10px 0", "color": "#0066cc"}}>{doc["title"]}</h3>
                        <p style={{"margin": "0", "color": "#666", "fontSize": "14px", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>{doc["text"][:100] if doc["text"] else "Empty document"}</p>
                    </div>
                </Link>
                for doc in ownDocuments
            ]}
        </div>

        {len(sharedDocuments) > 0 and <>
            <h2 style={{"marginTop": "40px"}}>Documents Shared With Me</h2>
            <div style={{"display": "grid", "gap": "15px", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))"}}>
                {[
                    <Link key={doc["id"]} to={f"/document/{doc['id']}"} style={{"textDecoration": "none"}}>
                        <div style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "background": "#f9f9f9", "cursor": "pointer", "transition": "all 0.2s"}}>
                            <h3 style={{"margin": "0 0 5px 0", "color": "#0066cc"}}>{doc["title"]}</h3>
                            <p style={{"margin": "0 0 10px 0", "color": "#999", "fontSize": "12px"}}>by {doc["owner"]}</p>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "14px", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>{doc["text"][:100] if doc["text"] else "Empty document"}</p>
                        </div>
                    </Link>
                    for doc in sharedDocuments
                ]}
            </div>
        </>}
    </div>
}
