import from "@jac/runtime" { Link, useNavigate }
import from store { add_entry }

def:pub NewPage -> JsxPage {
    has title: str = "",
        text: str = "",
        error: str = "",
        saving: bool = False,
        last_save_time: str = "";

    nav = useNavigate();

    can with entry {
        st = localStorage.getItem("journal_draft_title");
        if st is not None { title = st; }
        txt = localStorage.getItem("journal_draft_text");
        if txt is not None { text = txt; }
    }

    async def save_async {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        if not text.strip() {
            error = "Entry text is required";
            return;
        }

        saving = True;
        result = await add_entry(title, text);
        saving = False;

        if result is None {
            error = "Failed to save entry";
            return;
        }

        localStorage.removeItem("journal_draft_title");
        localStorage.removeItem("journal_draft_text");
        nav("/");
    }

    async def handle_save {
        await save_async();
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <h1>New Entry</h1>

        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Title</label>
            <input type="text" placeholder="Entry title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; localStorage.setItem("journal_draft_title", title); last_save_time = "Draft saved"; setTimeout(lambda { last_save_time = ""; }, 2000); }}
                style={{ display: "block", width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "16px" }}/>
        </div>

        <div style={{ marginBottom: "15px" }}>
            <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Entry</label>
            <textarea placeholder="Write your entry here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; localStorage.setItem("journal_draft_text", text); last_save_time = "Draft saved"; setTimeout(lambda { last_save_time = ""; }, 2000); }}
                style={{ display: "block", width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "16px", minHeight: "300px", fontFamily: "monospace" }}/>
        </div>

        {last_save_time and <p style={{ color: "#28a745", marginBottom: "10px", fontSize: "14px" }}>{last_save_time}</p>}
        {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}

        <div>
            <button onClick={lambda { handle_save(); }} disabled={saving} style={{ marginRight: "10px", cursor: "pointer", padding: "8px 15px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px" }}>Save Entry</button>
            <Link to="/" style={{ display: "inline-block", padding: "8px 15px", backgroundColor: "#6c757d", color: "white", textDecoration: "none", borderRadius: "4px" }}>Cancel</Link>
        </div>
    </div>
}
