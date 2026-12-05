import from "@jac/runtime" { Link, useParams, useNavigate }
import from main { get_document, update_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: dict[str, any] | None = None;
    has title: str = "";
    has text: str = "";
    has isOwner: bool = False;
    has shareUsername: str = "";
    has msg: str = "";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        document = await get_document(docId);
        if document is None {
            nav("/");
            return;
        }
        title = document["title"];
        text = document["text"];
        isOwner = document["is_owner"];
    }

    async def save {
        ok: bool = await update_document(docId, title, text);
        if ok {
            msg = "Saved";
        }
    }

    async def share {
        ok: bool = await share_document(docId, shareUsername);
        if ok {
            msg = "Shared with " + shareUsername;
            shareUsername = "";
        }
    }

    <div>
        <Link to="/">Back</Link>
        {document and <div>
            <h2>{title}</h2>
            <input value={title} onChange={lambda (e: ChangeEvent) { title = e.target.value; }} disabled={not isOwner} style={{ width: "100%", padding: "10px", marginBottom: "10px" }} />
            <textarea value={text} onChange={lambda (e: ChangeEvent) { text = e.target.value; }} disabled={not isOwner} style={{ width: "100%", minHeight: "400px", padding: "10px" }} />
            {isOwner and <button onClick={lambda { save(); }} style={{ marginTop: "10px", padding: "10px" }}>Save</button>}
            {msg and <p>{msg}</p>}
            {isOwner and <div style={{ marginTop: "20px" }}>
                <input value={shareUsername} onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }} placeholder="Username" />
                <button onClick={lambda { share(); }}>Share</button>
            </div>}
        </div>}
    </div>
}
