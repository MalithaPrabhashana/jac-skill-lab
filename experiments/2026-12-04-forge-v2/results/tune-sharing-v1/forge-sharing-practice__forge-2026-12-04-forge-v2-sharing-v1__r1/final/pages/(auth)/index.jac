import from "@jac/runtime" { Link, useNavigate }
import from store { Document, create_document, list_documents, delete_document, ListDocuments }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [],
        newTitle: str = "",
        error: str = "",
        user: str = "";

    can with entry { user = localStorage.getItem("username") or ""; }

    can with [user] entry { load(); }

    async def load {
        documents = await list_documents(user);
    }

    async def addDocument(e: FormEvent) {
        e.preventDefault();
        if not newTitle.strip() {
            error = "Title cannot be empty";
            return;
        }
        made: Document | None = None;
        made = await create_document(newTitle.strip(), "", user);
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        await load();
    }

    async def remove(doc_id: str) {
        await delete_document(doc_id, user);
        await load();
    }

    <div>
        <h1>My Documents</h1>
        <form onSubmit={addDocument} style={{"marginBottom": "20px"}}>
            <input placeholder="New document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={{"padding": "10px", "fontSize": "16px", "width": "300px"}}/>
            <button type="submit" style={{"marginLeft": "10px", "padding": "10px"}}>Create</button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
            {[
                <div key={jid(doc)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                    <h3 style={{"margin": "0 0 10px 0"}}>{doc.title or "(Untitled)"}</h3>
                    <p style={{"color": "#666", "margin": "0 0 10px 0", "height": "60px", "overflow": "hidden"}}>
                        {doc.text[:100] or "(No text)"}
                    </p>
                    <Link to={"/documents/" + jid(doc)} style={{"marginRight": "10px", "color": "#0066cc", "textDecoration": "none"}}>
                        Edit
                    </Link>
                    <button onClick={lambda { remove(jid(doc)); }}
                        style={{"backgroundColor": "#ff4444", "color": "white", "border": "none", "padding": "5px 10px", "cursor": "pointer", "borderRadius": "4px"}}>
                        Delete
                    </button>
                </div>
                for doc in documents
            ]}
        </div>
        {len(documents) == 0 and <p>No documents yet. Create one to get started!</p>}
    </div>
}
