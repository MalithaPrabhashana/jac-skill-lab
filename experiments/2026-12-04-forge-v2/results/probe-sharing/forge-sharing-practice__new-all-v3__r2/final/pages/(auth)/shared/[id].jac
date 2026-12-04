import from "@jac/runtime" { Link, useParams }
import from store { Document }

def:pub SharedDocumentPage -> JsxPage {
    has document: Document | None = None;

    params = useParams();
    docId: str = params["id"];

    can with [docId] entry {
        # TODO: implement shared document retrieval
    }

    <div>
        <Link to="/" style={{ color: "#2196F3", textDecoration: "none", marginBottom: "1rem", display: "inline-block" }}>← Back to documents</Link>

        {document is not None and <div>
            <div style={{ marginBottom: "2rem", padding: "1.5rem", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 1px 3px rgba(0,0,0,0.1)" }}>
                <h1 style={{ marginTop: 0, marginBottom: "1rem" }}>{document.title}</h1>
                <div style={{ padding: "1rem", backgroundColor: "#f5f5f5", borderRadius: "4px", whiteSpace: "pre-wrap", fontFamily: "monospace", lineHeight: "1.5", minHeight: "200px" }}>{document.text}</div>
                <p style={{ color: "#999", fontSize: "0.9rem", marginTop: "1rem" }}>This is a read-only shared document. You cannot edit it.</p>
            </div>
        </div>}

        {document is None and <p>Document not found</p>}
    </div>
}
