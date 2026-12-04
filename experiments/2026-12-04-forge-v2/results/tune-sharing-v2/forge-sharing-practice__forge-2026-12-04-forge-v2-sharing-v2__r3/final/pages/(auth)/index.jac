import from "@jac/runtime" { Link, useNavigate }
import from store { Document, create_document, list_documents }

def:pub HomePage -> JsxPage {
    has docs: list[Document] = [],
        newTitle: str = "";

    can with entry { load(); }

    async def load {
        docs = await list_documents();
    }

    async def addDocument(e: FormEvent) {
        e.preventDefault();
        if not newTitle.strip() {
            return;
        }
        await create_document(newTitle);
        newTitle = "";
        await load();
    }

    <div style={{"padding": "20px"}}>
        <h2>My Documents</h2>

        <form onSubmit={addDocument} style={{"marginBottom": "20px", "display": "flex", "gap": "10px"}}>
            <input placeholder="New document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={{"flex": "1", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px"}}/>
            <button type="submit" style={{"padding": "8px 16px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Create</button>
        </form>

        {len(docs) > 0 and <div>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(d)} style={{"padding": "12px", "borderBottom": "1px solid #eee"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <Link to={"/documents/" + jid(d)} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "16px"}}>
                                {d.title if d.title else "Untitled"}
                            </Link>
                        </div>
                    </li>
                    for d in docs
                ]}
            </ul>
        </div>}

        {len(docs) == 0 and <p style={{"color": "#666"}}>No documents yet. Create one to get started!</p>}
    </div>
}
