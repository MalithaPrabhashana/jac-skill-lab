import from "@jac/runtime" { Link }
import from store { Document, add_document, list_documents, delete_document }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [],
        title: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        documents = await list_documents();
    }

    async def addDocument(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not title.strip() {
            error = "Title cannot be empty";
            return;
        }
        made: Document | None = None;
        made = await add_document(title.strip(), "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        title = "";
        await load();
    }

    async def removeDocument(doc_id: str) {
        await delete_document(doc_id);
        await load();
    }

    <div>
        <h1>My Documents</h1>

        <form onSubmit={addDocument}>
            <input
                type="text"
                placeholder="New document title..."
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <button type="submit">
                Create
            </button>
        </form>

        {error and <div>
            {error}
        </div>}

        {len(documents) == 0 and <p>
            No documents yet. Create one to get started!
        </p>}

        {len(documents) > 0 and <div>
            {[
                <div key={jid(doc)}>
                    <div>
                        <h3>{doc.title}</h3>
                        <p>{len(doc.text)} characters</p>
                    </div>
                    <div>
                        <Link to={"/document/" + jid(doc)}>
                            Edit
                        </Link>
                        <button onClick={lambda { removeDocument(jid(doc)); }}>
                            Delete
                        </button>
                    </div>
                </div>
                for doc in documents
            ]}
        </div>}
    </div>
}
