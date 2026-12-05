import from "@jac/runtime" { Link }
import from store { Document, list_documents, add_document, delete_document, list_shared_with_me }

def:pub HomePage -> JsxPage {
    has docs: list[Document] = [],
        sharedDocs: list[dict[str, str]] = [],
        newTitle: str = "",
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        docs = await list_documents();
        sharedDocs = await list_shared_with_me();
    }

    async def createDoc {
        if not newTitle.strip() {
            error = "Title cannot be empty";
            return;
        }
        made: Document | None = None;
        made = await add_document(newTitle, "");
        if made is None {
            error = "Failed to create document";
            return;
        }
        error = "";
        newTitle = "";
        success = "Document created!";
        await load();
    }

    async def removeDoc(id: str) {
        ok: bool = False;
        ok = await delete_document(id);
        if ok {
            await load();
            success = "Document deleted";
        }
    }

    <div>
        <h1>📄 My Documents</h1>

        <div>
            <h3>Create New Document</h3>
            <input placeholder="Document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}/>
            <button onClick={lambda { createDoc(); }}>Create</button>
            {error and <p>{error}</p>}
            {success and <p>{success}</p>}
        </div>

        <div>
            <h2>Your Documents ({len(docs)})</h2>
            {len(docs) == 0 and <p>No documents yet. Create one to get started!</p>}
            <ul>
                {[
                    <li key={jid(d)}>
                        <Link to={"/documents/" + jid(d)}>
                            <strong>{<>{d.title}</> if d.title else <>(untitled)</>}</strong>
                        </Link>
                        <button onClick={lambda { removeDoc(jid(d)); }}>Delete</button>
                    </li>
                    for d in docs
                ]}
            </ul>
        </div>

        {len(sharedDocs) > 0 and <div>
            <h2>Shared With Me ({len(sharedDocs)})</h2>
            <ul>
                {[
                    <li key={s["id"]}>
                        <Link to={"/shared/" + s["id"]}>
                            <strong>{s["title"]}</strong>
                        </Link>
                        <span>(read-only)</span>
                    </li>
                    for s in sharedDocs
                ]}
            </ul>
        </div>}
    </div>
}
