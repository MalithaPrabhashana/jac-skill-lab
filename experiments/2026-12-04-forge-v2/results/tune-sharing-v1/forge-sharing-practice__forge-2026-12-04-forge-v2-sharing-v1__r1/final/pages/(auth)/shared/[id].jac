import from "@jac/runtime" { Link, useParams }
import from store { DocumentShare, ListSharedDocuments }

def:pub SharedDocumentPage -> JsxPage {
    has shared: list[DocumentShare] = [],
        document: DocumentShare | None = None,
        user: str = "";

    params = useParams();
    docId: str = params["id"];
    can with entry { user = localStorage.getItem("username") or ""; }

    can with [docId] entry { load(); }

    async def load {
        res = root spawn ListSharedDocuments(username=user);
        shared = res.reports;
        for doc in shared {
            if jid(doc) == docId {
                document = doc;
                break;
            }
        }
    }

    <div>
        {document is not None and <div>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/shared">← Back to Shared Documents</Link>
            </div>
            <div style={{"backgroundColor": "#f0f0f0", "padding": "15px", "borderRadius": "8px", "marginBottom": "20px"}}>
                <p style={{"margin": "0", "color": "#666"}}>Shared by <strong>{document.owner_username}</strong></p>
            </div>
            <h1 style={{"margin": "0 0 20px 0"}}>{document.document_title or "(Untitled)"}</h1>
            <div style={{"backgroundColor": "#fafafa", "border": "1px solid #ddd", "padding": "20px", "borderRadius": "8px", "minHeight": "400px", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>
                {document.document_text or "(Empty document)"}
            </div>
            <p style={{"color": "#999", "marginTop": "20px", "fontSize": "14px"}}>This is a read-only shared document.</p>
        </div>}
        {document is None and <div>
            <div style={{"marginBottom": "20px"}}>
                <Link to="/shared">← Back to Shared Documents</Link>
            </div>
            <p>Document not found.</p>
        </div>}
    </div>
}
