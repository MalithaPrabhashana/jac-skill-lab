import from "@jac/runtime" { Link, useParams }
import from store { Document, get_document }

def:pub SharedDocPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "";

    params = useParams();
    docId: str = params["id"];

    can with [docId] entry { load(); }

    async def load {
        doc = await get_document(docId);
        if doc is not None {
            title = doc.title;
            text = doc.text;
        }
    }

    <div>
        <Link to="/">← Back to Documents</Link>

        {doc is None and <p>Loading...</p>}

        {doc is not None and <div>
            <h1>{<>{title}</> if title else <>(untitled)</>}</h1>
            <p>📖 Read-only copy shared with you</p>

            <div>
                {text}
            </div>
        </div>}
    </div>
}
