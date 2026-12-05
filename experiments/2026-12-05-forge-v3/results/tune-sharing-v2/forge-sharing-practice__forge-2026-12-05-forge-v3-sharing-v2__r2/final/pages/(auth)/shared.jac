import from "@jac/runtime" { Link }
import from store { Document, list_shared_with_me }

def:pub SharedDocuments -> JsxPage {
    has shared: list[Document] = [];

    can with entry {
        load();
    }

    async def load {
        shared = await list_shared_with_me();
    }

    <div>
        <h1>Shared with Me</h1>

        {len(shared) == 0 and <p>No documents shared with you yet.</p>}

        {len(shared) > 0 and <div>
            <ul>
                {[
                    <li key={jid(doc)}>
                        <h3>{doc.title}</h3>
                        <p>{doc.content}</p>
                    </li>
                    for doc in shared
                ]}
            </ul>
        </div>}
    </div>
}
