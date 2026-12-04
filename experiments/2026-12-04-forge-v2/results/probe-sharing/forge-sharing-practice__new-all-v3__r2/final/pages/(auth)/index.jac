import from "@jac/runtime" { Link, useNavigate }
import from store { Document, add_document, list_my_documents, delete_document }

def:pub DocumentsPage -> JsxPage {
    has myDocuments: list[Document] = [],
        newTitle: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        myDocuments = await list_my_documents();
    }

    async def createDocument {
        if not newTitle.strip() {
            error = "Title required";
            return;
        }
        created: Document | None = None;
        created = await add_document(newTitle, "");
        if created is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        nav("/documents/" + jid(created));
    }

    async def deleteDoc(docId: str) {
        success: bool = False;
        success = await delete_document(docId);
        if success {
            await load();
        }
    }

    <div>
        <h1>My Documents</h1>

        <div style={{ marginBottom: "2rem", padding: "1.5rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
            <h2 style={{ marginTop: 0 }}>Create New Document</h2>
            <div style={{ display: "flex", gap: "1rem", marginBottom: "0.5rem" }}>
                <input placeholder="Document title" value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { createDocument(); } }}
                    style={{ flex: 1, padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px" }}/>
                <button onClick={lambda { createDocument(); }}
                    style={{ padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}>Create</button>
            </div>
            {error and <p style={{ color: "#d32f2f", margin: "0.5rem 0 0 0" }}>{error}</p>}
        </div>

        <div style={{ marginBottom: "2rem" }}>
            <h2>Your Documents</h2>
            {len(myDocuments) == 0 and <p style={{ color: "#666" }}>No documents yet. Create one to get started!</p>}
            <div style={{ display: "grid", gap: "1rem" }}>
                {[
                    <div key={jid(doc)} style={{ padding: "1rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                        <div style={{ flex: 1 }}>
                            <Link to={"/documents/" + jid(doc)} style={{ color: "#2196F3", textDecoration: "none", fontSize: "1.1rem", fontWeight: "bold" }}>{doc.title}</Link>
                            <p style={{ margin: "0.5rem 0 0 0", color: "#666", fontSize: "0.9rem" }}>{len(doc.text)} characters</p>
                        </div>
                        <button onClick={lambda { deleteDoc(jid(doc)); }}
                            style={{ padding: "0.5rem 1rem", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>Delete</button>
                    </div>
                    for doc in myDocuments
                ]}
            </div>
        </div>

    </div>
}
