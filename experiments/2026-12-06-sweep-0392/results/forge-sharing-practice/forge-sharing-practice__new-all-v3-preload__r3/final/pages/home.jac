import from "@jac/runtime" { Link, useNavigate }
import from store {
    Document,
    SharedDocument,
    add_document,
    list_documents,
    delete_document,
    list_shared_with_me,
    get_document
}

def:pub Home -> JsxPage {
    has docs: list[Document] = [];
    has sharedDocs: list[SharedDocument] = [];
    has newTitle: str = "";
    has newText: str = "";
    has error: str = "";
    has username: str = "";

    nav = useNavigate();

    can with entry {
        stored_username: str | None = localStorage.getItem("username");
        username = stored_username if stored_username else "";
        if not username {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        docs = await list_documents();
        sharedDocs = await list_shared_with_me();
    }

    async def addDoc {
        if not newTitle.strip() {
            error = "Title is required";
            return;
        }
        made: Document | None = None;
        made = await add_document(newTitle, newText);
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        newText = "";
        await load();
    }

    async def removeDoc(docId: str) {
        await delete_document(docId);
        await load();
    }

    <div style={{ maxWidth: "900px", margin: "0 auto" }}>
        <div style={{ marginBottom: "30px" }}>
            <h2>My Documents</h2>
            <div style={{ marginBottom: "15px" }}>
                <input
                    placeholder="Document title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{ width: "100%", padding: "8px", marginBottom: "5px", boxSizing: "border-box" }}
                />
                <textarea
                    placeholder="Document text"
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{ width: "100%", padding: "8px", minHeight: "80px", boxSizing: "border-box" }}
                />
                <button onClick={lambda { addDoc(); }} style={{ marginTop: "5px", padding: "8px 15px" }}>
                    Create Document
                </button>
            </div>
            {error and <p style={{ color: "red" }}>{error}</p>}

            {len(docs) == 0 and <p>No documents yet.</p>}
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li
                        key={jid(doc)}
                        style={{
                            padding: "10px",
                            border: "1px solid #ddd",
                            marginBottom: "10px",
                            borderRadius: "4px"
                        }}
                    >
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                            <div>
                                <Link
                                    to={"/documents/" + jid(doc)}
                                    style={{ textDecoration: "none", color: "blue", fontWeight: "bold" }}
                                >
                                    {doc.title}
                                </Link>
                                <p style={{ margin: "5px 0 0 0", color: "#666", fontSize: "14px" }}>
                                    {doc.text if len(doc.text) <= 50 else doc.text[:50] + "..."}
                                </p>
                            </div>
                            <button
                                onClick={lambda { removeDoc(jid(doc)); }}
                                style={{ padding: "5px 10px", color: "red" }}
                            >
                                Delete
                            </button>
                        </div>
                    </li>
                    for doc in docs
                ]}
            </ul>
        </div>

        <div style={{ borderTop: "2px solid #ccc", paddingTop: "20px" }}>
            <h2>Shared with Me</h2>
            {len(sharedDocs) == 0 and <p>No documents shared with you yet.</p>}
            <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li
                        key={sharedDoc.doc_id}
                        style={{
                            padding: "10px",
                            border: "1px solid #ddd",
                            marginBottom: "10px",
                            borderRadius: "4px",
                            backgroundColor: "#f9f9f9"
                        }}
                    >
                        <div>
                            <Link
                                to={"/shared/" + sharedDoc.doc_id}
                                style={{ textDecoration: "none", color: "blue", fontWeight: "bold" }}
                            >
                                {sharedDoc.title}
                            </Link>
                            <p style={{ margin: "5px 0", color: "#666", fontSize: "14px" }}>
                                Shared by: {sharedDoc.owner_username}
                            </p>
                        </div>
                    </li>
                    for sharedDoc in sharedDocs
                ]}
            </ul>
        </div>
    </div>
}
