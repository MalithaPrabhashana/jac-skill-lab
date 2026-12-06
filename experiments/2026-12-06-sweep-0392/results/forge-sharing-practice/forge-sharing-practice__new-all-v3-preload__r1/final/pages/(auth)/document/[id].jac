import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        text: str = "",
        shareUsername: str = "",
        error: str = "",
        success: str = "",
        saved: bool = True;

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        document = await get_document(docId);
        if document is not None {
            title = document.title;
            text = document.text;
        }
        saved = True;
        success = "";
    }

    async def saveDocument {
        error = "";
        if not title.strip() {
            error = "Title cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await update_document(docId, title.strip(), text);
        if not ok {
            error = "Failed to save document";
            return;
        }
        saved = True;
        success = "Saved!";
        await load();
    }

    async def shareDoc {
        error = "";
        success = "";
        if not shareUsername.strip() {
            error = "Please enter a username";
            return;
        }
        ok: bool = False;
        ok = await share_document(docId, shareUsername.strip());
        if not ok {
            error = "Failed to share document";
            return;
        }
        shareUsername = "";
        success = "Document shared!";
        await load();
    }

    <div>
        <Link to="/">
            ← Back to Documents
        </Link>

        {document is None and <div>
            Document not found
        </div>}

        {document is not None and <div>
            <div>
                <input
                    type="text"
                    value={title}
                    onChange={lambda (e: ChangeEvent) {
                        title = e.target.value;
                        saved = False;
                    }}
                    placeholder="Document title"
                />
                <textarea
                    value={text}
                    onChange={lambda (e: ChangeEvent) {
                        text = e.target.value;
                        saved = False;
                    }}
                    placeholder="Start typing..."
                />
            </div>

            <div>
                <button onClick={lambda { saveDocument(); }}>
                    💾 Save
                </button>

                {success and <div>
                    {success}
                </div>}

                <div>
                    <h3>Share</h3>
                    <input
                        type="text"
                        placeholder="Username to share with..."
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    />
                    <button onClick={lambda { shareDoc(); }}>
                        Share
                    </button>
                    {len(document.shared_with) > 0 and <div>
                        <p>Shared with:</p>
                        {[
                            <div key={user}>
                                {user}
                            </div>
                            for user in document.shared_with
                        ]}
                    </div>}
                </div>

                {error and <div>
                    {error}
                </div>}
            </div>
        </div>}
    </div>
}
