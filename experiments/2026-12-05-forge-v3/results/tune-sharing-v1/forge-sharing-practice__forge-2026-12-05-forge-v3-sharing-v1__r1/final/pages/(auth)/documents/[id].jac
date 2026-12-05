import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        content: str = "",
        shareUsername: str = "",
        message: str = "",
        error: str = "";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        document = await get_document(docId);
        if document is not None {
            title = document.title;
            content = document.content;
        }
        message = "";
        error = "";
    }

    async def save {
        if not title.strip() {
            error = "Title cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await update_document(docId, title, content);
        if ok {
            message = "Saved!";
            error = "";
            await load();
        } else {
            error = "Failed to save";
            message = "";
        }
    }

    async def share {
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await share_document(docId, shareUsername);
        if ok {
            message = "Shared with " + shareUsername + "!";
            error = "";
            shareUsername = "";
        } else {
            error = "Failed to share. User not found?";
            message = "";
        }
    }

    <div>
        <Link to="/">← Back</Link>

        {document is not None and <div>
            <input value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                placeholder="Document title"/>

            <textarea value={content}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                placeholder="Document content"/>

            <div>
                <button onClick={lambda { save(); }}>Save</button>
                {message and <span>{message}</span>}
                {error and <span>{error}</span>}
            </div>

            <div>
                <h3>Share this document</h3>
                <input placeholder="Username to share with" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}/>
                <button onClick={lambda { share(); }}>Share</button>
                {message and <p>{message}</p>}
                {error and <p>{error}</p>}
            </div>
        </div>}

        {document is None and <p>Loading...</p>}
    </div>
}
