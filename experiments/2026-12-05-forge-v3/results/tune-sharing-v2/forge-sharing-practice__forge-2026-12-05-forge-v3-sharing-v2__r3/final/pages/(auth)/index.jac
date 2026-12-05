import from "@jac/runtime" { useNavigate }
import from store { Document, add_document, list_documents, list_shared_documents }

def:pub Home -> JsxPage {
    has docs: list[Document] = [],
        shared: list[Document] = [],
        newTitle: str = "",
        newText: str = "",
        isCreating: bool = False,
        error: str = "",
        showForm: bool = False;

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        docs = await list_documents();
        shared = await list_shared_documents();
    }

    async def create {
        if not newTitle.strip() {
            error = "Title required";
            return;
        }
        isCreating = True;
        made: Document | None = None;
        made = await add_document(newTitle, newText);
        isCreating = False;
        if made is None {
            error = "Failed to create";
            return;
        }
        error = "";
        newTitle = "";
        newText = "";
        showForm = False;
        await load();
    }

    <div style={{ padding: "20px" }}>
        <h2>My Documents</h2>

        <button onClick={lambda { showForm = not showForm; }}
            style={{ marginBottom: "15px", padding: "8px 15px", cursor: "pointer", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px" }}>
            {"Cancel" if showForm else "+ New Document"}
        </button>

        {showForm and <div style={{ marginBottom: "20px", padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#f9f9f9" }}>
            <div style={{ marginBottom: "10px" }}>
                <input placeholder="Title" value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{ width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "14px", marginBottom: "10px" }}/>
            </div>
            <div style={{ marginBottom: "10px" }}>
                <textarea placeholder="Content" value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{ width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "14px", minHeight: "100px", fontFamily: "monospace" }}/>
            </div>
            <button onClick={lambda { create(); }} disabled={isCreating}
                style={{ padding: "8px 15px", cursor: "pointer", backgroundColor: "#0066cc", color: "white", border: "none", borderRadius: "4px" }}>
                {"Creating..." if isCreating else "Create"}
            </button>
            {error and <p style={{ color: "red", marginTop: "10px" }}>{error}</p>}
        </div>}

        {len(docs) == 0 and not showForm and <p style={{ color: "#666" }}>No documents yet. Create one to get started.</p>}

        <ul style={{ listStyle: "none", padding: "0", display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))", gap: "15px" }}>
            {[
                <li key={jid(d)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "4px", cursor: "pointer", backgroundColor: "white" }}
                    onClick={lambda { nav("/documents/" + jid(d)); }}>
                    <h3 style={{ margin: "0 0 5px 0", fontSize: "16px" }}>{d.title}</h3>
                    <p style={{ margin: "0", color: "#666", fontSize: "12px", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
                        {d.text or "(empty)"}
                    </p>
                </li>
                for d in docs
            ]}
        </ul>

        {len(shared) > 0 and <div>
            <h2 style={{ marginTop: "40px" }}>Shared with Me</h2>
            <ul style={{ listStyle: "none", padding: "0", display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))", gap: "15px" }}>
                {[
                    <li key={jid(d)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "4px", backgroundColor: "#f0f8ff", cursor: "pointer" }}
                        onClick={lambda { nav("/documents/" + jid(d)); }}>
                        <h3 style={{ margin: "0 0 5px 0", fontSize: "16px" }}>{d.title}</h3>
                        <p style={{ margin: "0", color: "#666", fontSize: "12px", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
                            {d.text or "(empty)"}
                        </p>
                    </li>
                    for d in shared
                ]}
            </ul>
        </div>}
    </div>
}
