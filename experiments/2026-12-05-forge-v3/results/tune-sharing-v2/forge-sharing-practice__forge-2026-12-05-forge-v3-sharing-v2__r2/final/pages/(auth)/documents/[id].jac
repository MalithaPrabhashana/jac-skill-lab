import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, delete_document, share_document, unshare_document }

def:pub DocumentEditor -> JsxPage {
    has document: Document | None = None;
    has title: str = "";
    has content: str = "";
    has error: str = "";
    has success: str = "";
    has shareUsername: str = "";
    has showShareForm: bool = False;

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry {
        load();
    }

    async def load {
        document = await get_document(docId);
        if document is None {
            error = "Document not found";
            return;
        }
        title = document.title;
        content = document.content;
    }

    async def saveDocument {
        if not title.strip() {
            error = "Title cannot be empty";
            return;
        }
        saved: bool = False;
        saved = await update_document(docId, title, content);
        if not saved {
            error = "Failed to save document";
            return;
        }
        error = "";
        success = "Document saved!";
        await load();
    }

    async def deleteDocument {
        if not confirm("Are you sure you want to delete this document?") { return; }
        deleted: bool = False;
        deleted = await delete_document(docId);
        if not deleted {
            error = "Failed to delete document";
            return;
        }
        nav("/");
    }

    async def shareDoc {
        if not shareUsername.strip() {
            error = "Please enter a username";
            return;
        }
        shared: bool = False;
        shared = await share_document(docId, shareUsername);
        if not shared {
            error = "Failed to share - user may not exist";
            return;
        }
        error = "";
        success = "Document shared!";
        shareUsername = "";
        showShareForm = False;
    }

    <div>
        <Link to="/">Back to Documents</Link>

        {error and <p>{error}</p>}
        {success and <p>{success}</p>}

        {document is not None and <div>
            <div>
                <label>Title</label>
                <input value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            </div>

            <div>
                <label>Content</label>
                <textarea value={content}
                    onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
            </div>

            <div>
                <button onClick={lambda { saveDocument(); }}>Save</button>
                <button onClick={lambda { showShareForm = not showShareForm; }}>Share</button>
                <button onClick={lambda { deleteDocument(); }}>Delete</button>
            </div>

            {showShareForm and <div>
                <h3>Share Document</h3>
                <p>Enter the username of the person you want to share this document with.</p>
                <input placeholder="Username" value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    onKeyDown={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" { shareDoc(); }
                    }}/>
                <button onClick={lambda { shareDoc(); }}>Share</button>
                <button onClick={lambda { showShareForm = False; shareUsername = ""; }}>Cancel</button>
            </div>}
        </div>}
    </div>
}
