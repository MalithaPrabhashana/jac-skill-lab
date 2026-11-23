import from "@jac/runtime" { Link, useParams }
import from store { Document, GetSharedDoc }

def:pub ViewPage -> JsxPage {
    has doc: Document | None = None,
        currentUser: str = "";

    params = useParams();
    docId: str = params["id"];

    async def loadDoc {
        res = root spawn GetSharedDoc(doc_id=docId, target_user=currentUser);
        if len(res.reports) > 0 {
            doc = res.reports[0];
        }
    }

    async can with [docId] entry {
        currentUser = "user";
        await loadDoc();
    }

    <div>
        <div style={{"marginBottom": "15px"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>← Back to Documents</Link>
        </div>
        {doc and <div>
            <h1 style={{"marginBottom": "20px"}}>{doc.title or "(untitled)"}</h1>
            <p style={{"fontSize": "14px", "color": "#666", "marginBottom": "20px"}}>Shared by {doc.owner_id} (read-only)</p>
            <div style={{"whiteSpace": "preWrap", "fontFamily": "monospace", "backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "lineHeight": "1.5"}}>
                {doc.text}
            </div>
        </div>}
        {not doc and <p style={{"color": "red"}}>Document not found or not shared with you</p>}
    </div>
}
