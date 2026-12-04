import from "@jac/runtime" { Link, useNavigate }
import from store { Document, create_document, list_my_documents, delete_document }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [],
        username: str = localStorage.getItem("username") or "",
        newTitle: str = "",
        error: str = "";

    nav = useNavigate();

    if not username {
        nav("/login");
    }

    can with [username] entry { load(); }

    async def load {
        documents = await list_my_documents(username);
    }

    async def createNew {
        if not newTitle.strip() {
            error = "Title cannot be empty";
            return;
        }
        made: Document | None = None;
        made = await create_document(newTitle, "", username);
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        await load();
    }

    async def deleteDoc(doc_id: str) {
        ok: bool = False;
        ok = await delete_document(doc_id, username);
        if ok {
            await load();
        }
    }

    <div style={{ maxWidth: "800px", margin: "0 auto", fontFamily: "system-ui, sans-serif" }}>
        <h1>My Documents</h1>

        <div style={{ marginBottom: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "4px" }}>
            <input
                placeholder="New document title"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { createNew(); } }}
                style={{ width: "calc(100% - 90px)", padding: "8px", marginRight: "10px" }}
            />
            <button onClick={lambda { createNew(); }} style={{ padding: "8px 15px", cursor: "pointer" }}>
                Create
            </button>
            {error and <p style={{ color: "#cc0000", marginTop: "10px" }}>{error}</p>}
        </div>

        {len(documents) > 0 and <ul style={{ listStyle: "none", padding: "0" }}>
            {[
                <li
                    key={jid(doc)}
                    style={{
                        padding: "12px",
                        marginBottom: "10px",
                        backgroundColor: "#fff",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        display: "flex",
                        justifyContent: "space-between",
                        alignItems: "center"
                    }}>
                    <Link
                        to={f"/documents/{jid(doc)}"}
                        style={{ flex: "1", textDecoration: "none", color: "#0066cc" }}>
                        <strong>{doc.title or "Untitled"}</strong>
                    </Link>
                    <button
                        onClick={lambda { deleteDoc(jid(doc)); }}
                        style={{ padding: "5px 10px", cursor: "pointer", marginLeft: "10px" }}>
                        Delete
                    </button>
                </li>
                for doc in documents
            ]}
        </ul>}

        {len(documents) == 0 and <p style={{ color: "#666", textAlign: "center", marginTop: "30px" }}>
            No documents yet. Create one to get started!
        </p>}
    </div>
}
