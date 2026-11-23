import from "@jac/runtime" { Link, useParams }
import from store { DocView, get_shared_doc }

def:pub SharedDocPage -> JsxPage {
    has doc: DocView | None = None;

    params = useParams();
    doc_id: str = params["id"];

    can with [doc_id] entry {
        load();
    }

    async def load {
        doc = await get_shared_doc(doc_id);
    }

    <div>
        <Link to="/shared">Shared with me</Link>
        <h1>{doc.title if doc else "Not found"}</h1>
        <p>{doc.body if doc else ""}</p>
    </div>
}
