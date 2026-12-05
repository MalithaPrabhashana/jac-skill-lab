import from "@jac/runtime" { Link }
import from store { Document, list_shared_documents }

def:pub SharedPage -> JsxPage {
    has shared: list[Document] = [];

    can with entry { load(); }

    async def load {
        shared = await list_shared_documents();
    }

    <div>
        <h1>Shared with me</h1>

        {len(shared) == 0 and <p>No documents have been shared with you yet.</p>}

        <ul>
            {[
                <li key={jid(d)}>
                    <div>
                        {d.title}
                    </div>
                    <div>
                        {d.content if len(d.content) < 200 else d.content[0:200] + "..."}
                    </div>
                </li>
                for d in shared
            ]}
        </ul>
    </div>
}
