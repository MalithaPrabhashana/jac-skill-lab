import from "@jac/runtime" { Link }
import from store { Document, create_document, list_documents }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [],
        title: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        documents = await list_documents();
    }

    async def addDocument {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        made: Document | None = None;
        made = await create_document(title, "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        title = "";
        await load();
    }

    <div>
        <h1>My Documents</h1>

        <div style={{ marginBottom: "30px", padding: "20px", backgroundColor: "#f5f5f5", borderRadius: "8px" }}>
            <h2 style={{ marginTop: 0 }}>Create New Document</h2>
            <input placeholder="Document title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { addDocument(); } }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", boxSizing: "border-box", fontSize: "14px" }}/>
            <button onClick={lambda { addDocument(); }} style={{ padding: "10px 20px", cursor: "pointer", fontSize: "14px" }}>
                Create
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>

        {<div>
                <h2>Your Documents ({len(documents)})</h2>
                <ul style={{ listStyle: "none", padding: 0 }}>
                    {[
                        <li key={jid(doc)} style={{ marginBottom: "12px" }}>
                            <Link to={f"/documents/{jid(doc)}"} style={{ textDecoration: "none", color: "#0066cc", fontSize: "16px", fontWeight: "500" }}>
                                {doc.title or "(Untitled)"}
                            </Link>
                        </li>
                        for doc in documents
                    ]}
                </ul>
            </div> if documents and len(documents) > 0 else <div style={{ color: "#666", fontStyle: "italic" }}>
                <p>No documents yet. Create one above!</p>
            </div>
        }
    </div>
}
