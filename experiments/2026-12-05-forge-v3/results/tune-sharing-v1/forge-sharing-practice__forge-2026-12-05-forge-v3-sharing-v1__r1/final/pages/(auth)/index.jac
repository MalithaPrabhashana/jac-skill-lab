import from "@jac/runtime" { Link, useNavigate }
import from store { Document, list_documents, add_document, delete_document }

def:pub DocumentsPage -> JsxPage {
    has documents: list[Document] = [],
        newTitle: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        documents = await list_documents();
    }

    async def add {
        made: Document | None = None;
        made = await add_document(newTitle);
        if made is None {
            error = "Title cannot be empty";
            return;
        }
        error = "";
        newTitle = "";
        await load();
    }

    async def remove(id: str) {
        await delete_document(id);
        await load();
    }

    <div>
        <h1>My Documents</h1>
        <div>
            <input placeholder="New document title" value={newTitle}
                onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}/>
            <button onClick={lambda { add(); }}>Create</button>
            {error and <p>{error}</p>}
        </div>

        {len(documents) == 0 and <p>No documents yet. Create one to get started!</p>}

        <ul>
            {[
                <li key={jid(d)}>
                    <Link to={"/documents/" + jid(d)}>
                        {d.title}
                    </Link>
                    <button onClick={lambda { remove(jid(d)); }}>Delete</button>
                </li>
                for d in documents
            ]}
        </ul>
    </div>
}
