import from "@jac/runtime" { Link, useParams }
import from store { Document, get_document, update_document, share_document }

def:pub DocumentPage -> JsxPage {
    has doc: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        saved: bool = False;

    params = useParams();
    docId: str = params["id"];

    can with [docId] entry { load(); }

    async def load {
        doc = await get_document(docId);
        if doc is not None {
            title = doc.title;
            text = doc.text;
            saved = True;
        }
    }

    async def save {
        ok: bool = False;
        ok = await update_document(docId, title, text);
        if ok {
            success = "Document saved!";
            saved = True;
            error = "";
        } else {
            error = "Failed to save document";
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
            success = "Document shared with " + shareUsername + "!";
            shareUsername = "";
            error = "";
        } else {
            error = "Could not find user '" + shareUsername + "'";
        }
    }

    <div>
        <Link to="/">← Back to Documents</Link>

        {doc is None and <p>Loading...</p>}

        {doc is not None and <div>
            <h1>Edit Document</h1>

            <input placeholder="Document title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; saved = False; }}/>

            <textarea placeholder="Document text" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; saved = False; }}/>

            <div>
                <button onClick={lambda { save(); }}>💾 Save Changes</button>
                {saved and <span>✓ All changes saved</span>}
            </div>

            {error and <p>{error}</p>}
            {success and <p>{success}</p>}

            <div>
                <h3>Share with Another User</h3>
                <p>They'll be able to read this document, but won't see your other documents.</p>
                <div>
                    <input placeholder="Username" value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}/>
                    <button onClick={lambda { share(); }}>Share</button>
                </div>
            </div>
        </div>}
    </div>
}
