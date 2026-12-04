import from "@jac/runtime" { Link }
import from main { list_documents, create_document }

def:pub DocumentsPage -> JsxPage {
    has docs: list[dict[str, any]] = [];
    has newTitle: str = "";
    has isLoading: bool = False;

    can with [len(docs)] entry {
        load_docs();
    }

    async def load_docs {
        isLoading = True;
        docs = await list_documents();
        isLoading = False;
    }

    async def create_new_doc {
        if not newTitle {
            return;
        }
        isLoading = True;
        await create_document(newTitle, "");
        newTitle = "";
        await load_docs();
        isLoading = False;
    }

    button_disabled = isLoading or not newTitle;
    button_opacity = "0.6" if button_disabled else "1";
    button_text = "..." if isLoading else "+ New";

    <div style={{maxWidth: "1200px", margin: "0 auto", padding: "0 1rem"}}>
        <div style={{marginBottom: "2rem"}}>
            <h2 style={{marginBottom: "1rem"}}>My Documents</h2>

            <div style={{display: "flex", gap: "0.5rem", marginBottom: "2rem", flexWrap: "wrap"}}>
                <input
                    placeholder="New document title..."
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { create_new_doc(); } }}
                    style={{flex: "1", minWidth: "200px", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem"}}
                />
                <button
                    onClick={lambda { create_new_doc(); }}
                    disabled={button_disabled}
                    style={{padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "#fff", border: "none", borderRadius: "4px", opacity: button_opacity}}
                >
                    {button_text}
                </button>
            </div>
        </div>

        {if isLoading { <p style={{color: "#999"}}>Loading...</p> }}

        {if not isLoading and len(docs) == 0 { <p style={{color: "#999"}}>No documents yet. Create one above!</p> }}

        {if not isLoading and len(docs) > 0 {
            <div style={{display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))", gap: "1rem"}}>
                <for doc in docs>
                    doc_id = doc['id'];
                    doc_title = doc['title'];
                    shared_with_list_items: list[str] = [];
                    if "shared_with" in doc {
                        shared_with_list_items = doc["shared_with"];
                    }
                    is_shared = len(shared_with_list_items) > 0;
                    shared_count = len(shared_with_list_items);
                    shared_text = f"Shared with {shared_count}";
                    <Link to={f"/documents/{doc_id}"} style={{textDecoration: "none"}}>
                        <div style={{padding: "1rem", backgroundColor: "#fff", border: "1px solid #e0e0e0", borderRadius: "8px", cursor: "pointer"}}>
                            <h3 style={{margin: "0 0 0.5rem 0", color: "#333"}}>
                                {doc_title}
                            </h3>
                            {if is_shared {
                                <div style={{fontSize: "0.9rem", color: "#999"}}>
                                    {shared_text}
                                </div>
                            }}
                        </div>
                    </Link>
                </for>
            </div>
        }}
    </div>
}
