import from "@jac/runtime" { Link, useNavigate }
import from store { Document, list_documents, add_document }

def:pub Home -> JsxPage {
    has documents: list[Document] = [];
    has newTitle: str = "";
    has error: str = "";
    has success: str = "";

    can with entry {
        load();
    }

    async def load {
        documents = await list_documents();
    }

    async def createDocument {
        if not newTitle.strip() {
            error = "Please enter a title";
            return;
        }
        made: Document | None = None;
        made = await add_document(newTitle, "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        success = "Document created!";
        newTitle = "";
        await load();
    }

    <div>
        <h1>My Documents</h1>

        <div>
            <h3>Create New Document</h3>
            <input placeholder="Document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) {
                    if e.key == "Enter" { createDocument(); }
                }}/>
            <button onClick={lambda { createDocument(); }}>Create</button>
        </div>

        {error and <p>{error}</p>}
        {success and <p>{success}</p>}

        {len(documents) == 0 and <p>No documents yet. Create one to get started!</p>}

        {len(documents) > 0 and <div>
            <h3>Your Documents</h3>
            <ul>
                {[
                    <li key={jid(doc)}>
                        <Link to={"/documents/" + jid(doc)}>
                            {doc.title}
                        </Link>
                    </li>
                    for doc in documents
                ]}
            </ul>
        </div>}
    </div>
}
