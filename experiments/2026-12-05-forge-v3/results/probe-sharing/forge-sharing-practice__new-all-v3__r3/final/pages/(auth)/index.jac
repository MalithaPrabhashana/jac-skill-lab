import from "@jac/runtime" {
    Link, useNavigate
}
import from main {
    create_document, get_my_documents
}

def:pub DocumentsPage -> JsxPage {
    has documents: list[dict[str, any]] = [];
    has newTitle: str = "";
    has isCreating: bool = False;
    has showNewForm: bool = False;

    nav = useNavigate();

    can with [] entry { load(); }

    async def load {
        docs: list[dict[str, any]] | None = None;
        docs = await get_my_documents();
        if docs {
            documents = docs;
        }
    }

    async def createNewDocument {
        if not newTitle {
            return;
        }

        isCreating = True;
        await create_document(newTitle, "");

        newTitle = "";
        showNewForm = False;
        isCreating = False;

        docs: list[dict[str, any]] | None = None;
        docs = await get_my_documents();
        if docs {
            documents = docs;
        }
    }

    <div>
        <div style={{
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center",
            marginBottom: "2rem"
        }}>
            <h1>My Documents</h1>
            <button
                onClick={lambda { showNewForm = not showNewForm; }}
                style={{
                    padding: "0.75rem 1.5rem",
                    backgroundColor: "#28a745",
                    color: "white",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer",
                    fontSize: "1rem",
                    fontWeight: "bold"
                }}
            >
                + New Document
            </button>
        </div>

        {showNewForm and <div style={{
            marginBottom: "2rem",
            padding: "1rem",
            border: "1px solid #ddd",
            borderRadius: "4px",
            backgroundColor: "#f9f9f9"
        }}>
            <input
                type="text"
                placeholder="Document title"
                value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                style={{
                    width: "100%",
                    padding: "0.75rem",
                    marginBottom: "1rem",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    fontSize: "1rem",
                    boxSizing: "border-box"
                }}
                disabled={isCreating}
            />
            <div style={{display: "flex", gap: "0.5rem"}}>
                <button
                    onClick={lambda { createNewDocument(); }}
                    style={{
                        flex: 1,
                        padding: "0.75rem",
                        backgroundColor: "#28a745",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold"
                    }}
                    disabled={isCreating or not newTitle}
                >
                    Create
                </button>
                <button
                    onClick={lambda { showNewForm = False; newTitle = ""; }}
                    style={{
                        flex: 1,
                        padding: "0.75rem",
                        backgroundColor: "#6c757d",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold"
                    }}
                    disabled={isCreating}
                >
                    Cancel
                </button>
            </div>
        </div>}

        {len(documents) > 0 and <div>
            <div style={{display: "grid", gap: "1rem"}}>
                {for doc in documents {
                    <div key={doc["id"]} style={{
                        padding: "1rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        display: "flex",
                        justifyContent: "space-between",
                        alignItems: "center",
                        backgroundColor: "white"
                    }}>
                        <div>
                            <h3 style={{margin: "0 0 0.5rem 0"}}>{doc["title"]}</h3>
                            <p style={{margin: "0", color: "#666", fontSize: "0.9rem"}}>
                                {len(doc["text"])} characters
                            </p>
                        </div>
                        <Link
                            to={"/documents/" + doc["id"]}
                            style={{
                                padding: "0.5rem 1rem",
                                backgroundColor: "#007bff",
                                color: "white",
                                textDecoration: "none",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            Open
                        </Link>
                    </div>
                }}
            </div>
        </div>}

        {len(documents) == 0 and <div style={{
            textAlign: "center",
            padding: "2rem",
            color: "#666"
        }}>
            <p>No documents yet. Create one to get started!</p>
        </div>}
    </div>
}
