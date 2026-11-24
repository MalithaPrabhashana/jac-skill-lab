import from "@jac/runtime" { useNavigate }
import from store { Note, create_note }

def:pub NewNotePage -> JsxPage {
    has title: str = "";
    has content: str = "";
    has error: str = "";

    nav = useNavigate();

    async def save {
        if not title.strip() or not content.strip() {
            error = "Title and content are required";
            return;
        }
        result: Note | None = None;
        result = await create_note(title, content);
        if result is None {
            error = "Failed to create note";
            return;
        }
        nav("/notes/" + jid(result));
    }

    <div style={dict(maxWidth="800px", margin="0 auto")}>
        <h1>Create a New Note</h1>

        <div style={dict(marginBottom="20px")}>
            <label style={dict(display="block", marginBottom="8px", fontWeight="bold")}>Title</label>
            <input type="text" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                placeholder="Note title"
                style={dict(width="100%", padding="10px", fontSize="16px", border="1px solid #ddd", borderRadius="4px", boxSizing="border-box")}/>
        </div>

        <div style={dict(marginBottom="20px")}>
            <label style={dict(display="block", marginBottom="8px", fontWeight="bold")}>Content</label>
            <textarea value={content}
                onChange={lambda (e: ChangeEvent) { content = e.target.value; }}
                placeholder="Write your note here..."
                style={dict(width="100%", padding="10px", fontSize="16px", border="1px solid #ddd", borderRadius="4px", minHeight="300px", boxSizing="border-box")}/>
        </div>

        <div style={dict(display="flex", gap="10px")}>
            <button onClick={lambda { save(); }}
                style={dict(padding="10px 20px", fontSize="16px", backgroundColor="#007bff", color="white", border="none", borderRadius="4px")}>
                Save Note
            </button>
            <button onClick={lambda { nav("/"); }}
                style={dict(padding="10px 20px", fontSize="16px", backgroundColor="#ddd", border="none", borderRadius="4px")}>
                Cancel
            </button>
        </div>

        {error and <p style={dict(color="red", marginTop="20px")}>{error}</p>}
    </div>
}
