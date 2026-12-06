import from "@jac/runtime" { Link, useNavigate }
import from store { Document, list_documents, add_document }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [];
    has newTitle: str = "";
    has error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        documents = await list_documents();
    }

    async def handleCreate {
        if not newTitle.strip() {
            error = "Title cannot be empty";
            return;
        }
        made: Document | None = None;
        made = await add_document(newTitle, "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        await load();
    }

    <div style={{"maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        <h1>My Documents</h1>

        <div style={{"backgroundColor": "white", "padding": "20px", "borderRadius": "8px", "marginBottom": "20px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
            <h2 style={{"marginTop": "0"}}>Create New Document</h2>
            <div style={{"display": "flex", "gap": "10px"}}>
                <input
                    placeholder="Document title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" {
                            handleCreate();
                        }
                    }}
                    style={{"flex": "1", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}
                />
                <button
                    onClick={lambda { handleCreate(); }}
                    style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"}}
                >
                    Create
                </button>
            </div>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            {len(documents) > 0 and <div>
                <h2>Documents ({len(documents)})</h2>
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(d)} style={{"backgroundColor": "white", "padding": "15px", "marginBottom": "10px", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                            <div>
                                <Link to={"/documents/" + jid(d)} style={{"fontSize": "16px", "fontWeight": "bold", "color": "#2196F3", "textDecoration": "none"}}>
                                    {d.title}
                                </Link>
                                <p style={{"margin": "5px 0 0 0", "color": "#666", "fontSize": "14px"}}>
                                    {len(d.text)} characters
                                </p>
                            </div>
                            <Link to={"/documents/" + jid(d)} style={{"padding": "8px 15px", "backgroundColor": "#2196F3", "color": "white", "textDecoration": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Edit
                            </Link>
                        </li>
                        for d in documents
                    ]}
                </ul>
            </div> or <p style={{"color": "#666"}}>No documents yet. Create one to get started!</p>}
        </div>
    </div>
}
