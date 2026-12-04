import from "@jac/runtime" { Link }
import from main { get_user_documents, create_document }

def:pub DocumentsPage -> JsxPage {
    has documents: list[dict[str, any]] = [];
    has newTitle: str = "";
    has msg: str = "";

    can with [True] entry { load(); }

    async def load {
        documents = await get_user_documents();
    }

    async def create {
        if newTitle.strip() == "" {
            msg = "Please enter a title";
            return;
        }
        result: any = await create_document(newTitle, "");
        newTitle = "";
        msg = "Created";
        await load();
    }

    has count: int = len(documents);

    <div>
        <h2>My Documents</h2>

        <div style={{ marginBottom: "20px", padding: "15px" }}>
            <h3>Create New</h3>
            <input placeholder="Title" value={newTitle} onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }} style={{ width: "100%", padding: "10px", marginBottom: "10px" }} />
            <button onClick={lambda { create(); }} style={{ padding: "10px 20px" }}>Create</button>
            {msg and <p>{msg}</p>}
        </div>

        {count > 0 and <div>
            <h3>Your Documents</h3>
            <p>Documents list will appear here</p>
        </div>}

        {count == 0 and <p>No documents yet</p>}
    </div>
}
