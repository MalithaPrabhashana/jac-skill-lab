import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Document, get_document, update_document, share_document, get_shared_users }

def:pub DocumentPage -> JsxPage {
    has document: Document | None = None,
        title: str = "",
        text: str = "",
        username: str = localStorage.getItem("username") or "",
        isOwner: bool = False,
        saved: bool = True,
        shareUsername: str = "",
        sharedUsers: list[str] = [],
        shareError: str = "";

    params = useParams();
    doc_id: str = params["id"];
    nav = useNavigate();

    if not username {
        nav("/login");
    }

    can with [doc_id, username] entry { load(); }

    async def load {
        document = await get_document(doc_id, username);
        if document is None {
            nav("/");
            return;
        }
        title = document.title;
        text = document.text;
        isOwner = document.owner == username;
        sharedUsers = await get_shared_users(doc_id, username) if isOwner else [];
    }

    async def save {
        ok: bool = False;
        ok = await update_document(doc_id, title, text, username);
        if ok {
            saved = True;
            await load();
        }
    }

    async def share {
        if not shareUsername.strip() {
            shareError = "Username cannot be empty";
            return;
        }
        if shareUsername == username {
            shareError = "Cannot share with yourself";
            return;
        }
        ok: bool = False;
        ok = await share_document(doc_id, shareUsername, username);
        if ok {
            shareError = "";
            shareUsername = "";
            await load();
        } else {
            shareError = "Failed to share (already shared?)";
        }
    }

    titleBg: str = "#e8e8e8";
    textBg: str = "#e8e8e8";
    btnBg: str = "#0066cc";
    btnColor: str = "#fff";

    if isOwner {
        titleBg = "#fff";
        textBg = "#fff";
    }

    if saved {
        btnBg = "#ccc";
        btnColor = "#666";
    }

    <div>
    {document and <div style={{ maxWidth: "900px", margin: "0 auto", fontFamily: "system-ui, sans-serif" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "20px" }}>
            <Link to="/" style={{ textDecoration: "none", color: "#0066cc" }}>← Back to documents</Link>
            {not saved and <span style={{ color: "#cc6600" }}>Unsaved changes</span>}
        </div>

        <div style={{ marginBottom: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "4px" }}>
            <input
                type="text"
                value={title}
                disabled={not isOwner}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; saved = False; }}
                placeholder="Document title"
                style={{
                    width: "100%",
                    padding: "10px",
                    fontSize: "18px",
                    fontWeight: "bold",
                    border: "1px solid #ddd",
                    borderRadius: "4px",
                    boxSizing: "border-box",
                    backgroundColor: titleBg
                }}
            />
        </div>

        <textarea
            value={text}
            disabled={not isOwner}
            onChange={lambda (e: ChangeEvent) { text = e.target.value; saved = False; }}
            placeholder="Document content..."
            style={{
                width: "100%",
                height: "400px",
                padding: "10px",
                border: "1px solid #ddd",
                borderRadius: "4px",
                fontFamily: "monospace",
                resize: "vertical",
                boxSizing: "border-box",
                backgroundColor: textBg
            }}
        />

        {isOwner and <div style={{ marginTop: "15px", display: "flex", gap: "10px" }}>
            <button
                onClick={lambda { save(); }}
                style={{
                    padding: "10px 20px",
                    cursor: "pointer",
                    backgroundColor: btnBg,
                    color: btnColor,
                    border: "none",
                    borderRadius: "4px"
                }}
                disabled={saved}>
                Save
            </button>
        </div>}

        {isOwner and <div style={{ marginTop: "30px", padding: "15px", backgroundColor: "#f9f9f9", borderRadius: "4px" }}>
            <h3 style={{ marginTop: "0" }}>Share this document</h3>
            <div style={{ marginBottom: "10px" }}>
                <input
                    type="text"
                    placeholder="Username to share with"
                    value={shareUsername}
                    onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                    onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" { share(); } }}
                    style={{ width: "calc(100% - 90px)", padding: "8px", marginRight: "10px" }}
                />
                <button onClick={lambda { share(); }} style={{ padding: "8px 15px", cursor: "pointer" }}>
                    Share
                </button>
            </div>
            {shareError and <p style={{ color: "#cc0000", margin: "5px 0" }}>{shareError}</p>}

            {len(sharedUsers) > 0 and <div style={{ marginTop: "15px" }}>
                <p style={{ fontWeight: "bold", marginTop: "0" }}>Shared with:</p>
                <ul style={{ listStyle: "none", padding: "0", margin: "0" }}>
                    {[
                        <li key={user} style={{ padding: "5px 0", color: "#666" }}>
                            • {user}
                        </li>
                        for user in sharedUsers
                    ]}
                </ul>
            </div>}
        </div>}

        {not isOwner and <div style={{ marginTop: "20px", padding: "15px", backgroundColor: "#f0f8ff", borderRadius: "4px" }}>
            <p style={{ color: "#666" }}>This document is shared with you. You can read it but not edit.</p>
        </div>}
    </div>}

    {not document and <div style={{ textAlign: "center", marginTop: "50px", fontFamily: "system-ui, sans-serif" }}>
        <p>Loading...</p>
    </div>}
    </div>
}
