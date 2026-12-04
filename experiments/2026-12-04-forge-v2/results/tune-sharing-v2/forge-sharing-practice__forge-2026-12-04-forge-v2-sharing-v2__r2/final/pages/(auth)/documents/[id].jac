import from "@jac/runtime" { Link, useParams, useNavigate }
import from main { get_document, update_document, delete_document, share_document }

def:pub DocumentPage -> JsxPage {
    has doc: dict[str, any] | None = None;
    has title: str = "";
    has text: str = "";
    has shareUsername: str = "";
    has isLoading: bool = False;
    has isSaving: bool = False;
    has shareError: str = "";

    params = useParams();
    docId: str = params["id"];
    nav = useNavigate();

    can with [docId] entry {
        load_doc();
    }

    async def load_doc {
        isLoading = True;
        doc = await get_document(docId);
        isLoading = False;
        if doc {
            title = doc.get("title", "");
            text = doc.get("text", "");
        }
    }

    async def save_changes {
        if not doc {
            return;
        }
        isSaving = True;
        success: bool = await update_document(docId, title, text);
        isSaving = False;
        if success {
            shareError = "";
        }
    }

    async def share_with_user {
        if not shareUsername {
            shareError = "Please enter a username";
            return;
        }
        shareError = "";
        success: bool = await share_document(docId, shareUsername);
        if success {
            shareUsername = "";
            await load_doc();
        } else {
            shareError = "Could not share document";
        }
    }

    save_opacity = "0.6" if isSaving else "1";
    save_text = "Saving..." if isSaving else "Save";

    shared_with_list: list[str] = [];
    if doc and "shared_with" in doc {
        shared_with_list = doc["shared_with"];
    }

    <div style={{maxWidth: "1200px", margin: "0 auto", padding: "0 1rem"}}>
        <Link to="/" style={{color: "#2196F3", textDecoration: "none", marginBottom: "1rem", display: "block"}}>
            ← Back to documents
        </Link>

        {if isLoading { <p style={{color: "#999"}}>Loading document...</p> }}

        {if not isLoading and doc is None { <p style={{color: "#c33"}}>Document not found</p> }}

        {if not isLoading and doc {
            <div>
                <div style={{backgroundColor: "#fff", padding: "2rem", borderRadius: "8px", marginBottom: "2rem", boxShadow: "0 2px 4px rgba(0,0,0,0.1)"}}>
                    <input
                        value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                        placeholder="Document title"
                        style={{width: "100%", fontSize: "1.5rem", fontWeight: "bold", marginBottom: "1rem", padding: "0.5rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box"}}
                    />

                    <textarea
                        value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        placeholder="Your document text..."
                        style={{width: "100%", minHeight: "400px", padding: "1rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", fontFamily: "monospace", boxSizing: "border-box"}}
                    />

                    <div style={{marginTop: "1rem", display: "flex", gap: "0.5rem", flexWrap: "wrap"}}>
                        <button
                            onClick={lambda { save_changes(); }}
                            disabled={isSaving}
                            style={{padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "#fff", border: "none", borderRadius: "4px", opacity: save_opacity}}
                        >
                            {save_text}
                        </button>
                    </div>
                </div>

                <div style={{backgroundColor: "#fff", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)"}}>
                    <h3 style={{marginTop: "0"}}>Share this document</h3>

                    {if len(shared_with_list) > 0 {
                        <div style={{marginBottom: "1rem"}}>
                            <p style={{color: "#666", fontSize: "0.9rem"}}>Shared with:</p>
                            <div style={{display: "flex", gap: "0.5rem", flexWrap: "wrap"}}>
                                <for username in shared_with_list>
                                    <span style={{display: "inline-flex", alignItems: "center", gap: "0.5rem", padding: "0.5rem 0.75rem", backgroundColor: "#e3f2fd", borderRadius: "4px", fontSize: "0.9rem"}}>
                                        {username}
                                    </span>
                                </for>
                            </div>
                        </div>
                    }}

                    <div style={{display: "flex", gap: "0.5rem"}}>
                        <input
                            placeholder="Enter username"
                            value={shareUsername}
                            onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                            onKeyPress={lambda (e: KeyboardEvent) { if e.key == "Enter" { share_with_user(); } }}
                            style={{flex: "1", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem"}}
                        />
                        <button
                            onClick={lambda { share_with_user(); }}
                            style={{padding: "0.75rem 1.5rem", backgroundColor: "#2196F3", color: "#fff", border: "none", borderRadius: "4px", cursor: "pointer"}}
                        >
                            Share
                        </button>
                    </div>

                    {if shareError { <p style={{color: "#c33", marginTop: "0.5rem"}}>
                        {shareError}
                    </p> }}
                </div>
            </div>
        }}
    </div>
}
