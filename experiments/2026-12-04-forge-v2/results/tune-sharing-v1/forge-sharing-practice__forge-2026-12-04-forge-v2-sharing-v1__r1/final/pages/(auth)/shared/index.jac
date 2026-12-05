import from "@jac/runtime" { Link }
import from store { DocumentShare, ListSharedDocuments }

def:pub SharedPage -> JsxPage {
    has shared: list[DocumentShare] = [],
        user: str = "";

    can with entry { user = localStorage.getItem("username") or ""; }

    can with [user] entry { load(); }

    async def load {
        res = root spawn ListSharedDocuments(username=user);
        shared = res.reports;
    }

    <div>
        <h1>Documents Shared With Me</h1>
        {len(shared) == 0 and <p>No documents have been shared with you yet.</p>}
        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "15px"}}>
            {[
                <div key={jid(doc)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                    <h3 style={{"margin": "0 0 10px 0"}}>{doc.document_title or "(Untitled)"}</h3>
                    <p style={{"color": "#666", "margin": "0 0 5px 0"}}>From: <strong>{doc.owner_username}</strong></p>
                    <p style={{"color": "#666", "margin": "0 0 10px 0", "height": "60px", "overflow": "hidden"}}>
                        {doc.document_text[:100] or "(No text)"}
                    </p>
                    <Link to={"/shared/" + jid(doc)} style={{"marginRight": "10px", "color": "#0066cc", "textDecoration": "none"}}>
                        View
                    </Link>
                </div>
                for doc in shared
            ]}
        </div>
    </div>
}
