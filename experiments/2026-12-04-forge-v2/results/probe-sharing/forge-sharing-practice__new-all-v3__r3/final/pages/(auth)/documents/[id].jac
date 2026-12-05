import from "@jac/runtime" {
    Link, useParams, useNavigate
}
import from main {
    get_document, update_document, share_document, delete_document
}

def:pub DocumentEditor -> JsxPage {
    has document: dict[str, any] | None = None;
    has title: str = "";
    has text: str = "";
    has docId: str = "";
    has isLoading: bool = True;
    has isSaving: bool = False;
    has showShareModal: bool = False;
    has shareUsername: str = "";
    has shareError: str = "";
    has shareSuccess: str = "";
    has sharedWith: list[str] = [];

    params = useParams();
    nav = useNavigate();

    can with [docId] entry { load(); }

    async def load {
        docId = params["id"];
        isLoading = True;
        doc: dict[str, any] | None = None;
        doc = await get_document(docId);

        if doc {
            document = doc;
            title = doc["title"];
            text = doc["text"];
            sharedWith = doc["shared_with"] if "shared_with" in doc else [];
        }
        isLoading = False;
    }

    async def saveChanges {
        if not document {
            return;
        }

        isSaving = True;
        success: bool = False;
        success = await update_document(docId, title, text);
        isSaving = False;

        if success {
            document["title"] = title;
            document["text"] = text;
        }
    }

    async def shareDoc {
        if not shareUsername {
            shareError = "Please enter a username";
            return;
        }

        if shareUsername in sharedWith {
            shareError = "Already shared with this user";
            return;
        }

        shareError = "";
        success: bool = False;
        success = await share_document(docId, shareUsername);

        if success {
            sharedWith.append(shareUsername);
            shareSuccess = "Shared with " + shareUsername;
            shareUsername = "";
        } else {
            shareError = "Failed to share document";
        }
    }

    async def deleteDoc {
        if not confirm("Are you sure you want to delete this document?") {
            return;
        }

        success: bool = False;
        success = await delete_document(docId);

        if success {
            nav("/");
        }
    }

    <div>
        {isLoading and <div style={{textAlign: "center", padding: "2rem"}}>
            <p>Loading...</p>
        </div>}

        {not isLoading and document and <div>
        <div style={{marginBottom: "2rem"}}>
            <Link to="/" style={{
                display: "inline-block",
                marginBottom: "1rem",
                color: "#007bff",
                textDecoration: "none"
            }}>
                Back to documents
            </Link>

            <div style={{marginBottom: "1rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                    Title
                </label>
                <input
                    type="text"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        boxSizing: "border-box"
                    }}
                    disabled={isSaving}
                />
            </div>

            <div style={{marginBottom: "1rem"}}>
                <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                    Content
                </label>
                <textarea
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{
                        width: "100%",
                        minHeight: "400px",
                        padding: "0.75rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        fontFamily: "monospace",
                        boxSizing: "border-box"
                    }}
                    disabled={isSaving}
                />
            </div>

            <div style={{display: "flex", gap: "1rem", marginBottom: "2rem"}}>
                <button
                    onClick={lambda { saveChanges(); }}
                    style={{
                        padding: "0.75rem 1.5rem",
                        backgroundColor: "#007bff",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold",
                        fontSize: "1rem"
                    }}
                    disabled={isSaving}
                >
                    Save
                </button>

                <button
                    onClick={lambda { showShareModal = True; }}
                    style={{
                        padding: "0.75rem 1.5rem",
                        backgroundColor: "#17a2b8",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold",
                        fontSize: "1rem"
                    }}
                >
                    Share
                </button>

                <button
                    onClick={lambda { deleteDoc(); }}
                    style={{
                        padding: "0.75rem 1.5rem",
                        backgroundColor: "#dc3545",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontWeight: "bold",
                        fontSize: "1rem"
                    }}
                >
                    Delete
                </button>
            </div>

            {len(sharedWith) > 0 and <div style={{
                padding: "1rem",
                backgroundColor: "#e7f3ff",
                borderRadius: "4px",
                marginBottom: "1rem",
                border: "1px solid #b3d9ff"
            }}>
                <strong>Shared with:</strong>
                <div style={{marginTop: "0.5rem"}}>
                    {for username in sharedWith {
                        <div key={username} style={{
                            display: "inline-block",
                            padding: "0.25rem 0.75rem",
                            backgroundColor: "#0066cc",
                            color: "white",
                            borderRadius: "12px",
                            marginRight: "0.5rem",
                            marginBottom: "0.5rem",
                            fontSize: "0.9rem"
                        }}>
                            {username}
                        </div>
                    }}
                </div>
            </div>}
        </div>

        {showShareModal and <div style={{
            position: "fixed",
            top: "0",
            left: "0",
            right: "0",
            bottom: "0",
            backgroundColor: "rgba(0,0,0,0.5)",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            zIndex: "1000"
        }}>
            <div style={{
                backgroundColor: "white",
                padding: "2rem",
                borderRadius: "8px",
                boxShadow: "0 4px 16px rgba(0,0,0,0.2)",
                maxWidth: "400px",
                width: "90%"
            }}>
                <h2 style={{marginTop: "0"}}>Share Document</h2>

                <div style={{marginBottom: "1rem"}}>
                    <label style={{display: "block", marginBottom: "0.5rem", fontWeight: "bold"}}>
                        Username
                    </label>
                    <input
                        type="text"
                        placeholder="Enter username"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                        style={{
                            width: "100%",
                            padding: "0.75rem",
                            border: "1px solid #ddd",
                            borderRadius: "4px",
                            fontSize: "1rem",
                            boxSizing: "border-box"
                        }}
                    />
                </div>

                {shareError and <div style={{
                    marginBottom: "1rem",
                    padding: "0.75rem",
                    backgroundColor: "#f8d7da",
                    color: "#721c24",
                    borderRadius: "4px",
                    border: "1px solid #f5c6cb"
                }}>
                    {shareError}
                </div>}

                {shareSuccess and <div style={{
                    marginBottom: "1rem",
                    padding: "0.75rem",
                    backgroundColor: "#d4edda",
                    color: "#155724",
                    borderRadius: "4px",
                    border: "1px solid #c3e6cb"
                }}>
                    {shareSuccess}
                </div>}

                <div style={{display: "flex", gap: "0.5rem"}}>
                    <button
                        onClick={lambda { shareDoc(); }}
                        style={{
                            flex: 1,
                            padding: "0.75rem",
                            backgroundColor: "#17a2b8",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontWeight: "bold"
                        }}
                    >
                        Share
                    </button>
                    <button
                        onClick={lambda { showShareModal = False; shareError = ""; shareSuccess = ""; shareUsername = ""; }}
                        style={{
                            flex: 1,
                            padding: "0.75rem",
                            backgroundColor: "#6c757d",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontWeight: "bold"
                        }}
                    >
                        Close
                    </button>
                </div>
            </div>
        </div>}
    </div>}

        {not isLoading and not document and <div style={{
            textAlign: "center",
            padding: "2rem"
        }}>
            <p>Document not found.</p>
            <Link to="/" style={{color: "#007bff", textDecoration: "none"}}>
                Back to documents
            </Link>
        </div>}
    </div>
}
