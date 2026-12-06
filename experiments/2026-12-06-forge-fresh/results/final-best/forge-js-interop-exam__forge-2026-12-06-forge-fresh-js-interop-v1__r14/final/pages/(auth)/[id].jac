import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Entry, get_entry, update_entry }

def:pub EntryPage -> JsxPage {
    has loaded_entry: Entry | None = None,
        title: str = "",
        text: str = "",
        error: str = "",
        saving: bool = False,
        last_save_time: str = "",
        loading: bool = True;

    params = useParams();
    entry_id: str = params["id"];
    nav = useNavigate();

    can with [entry_id] entry { load(); }

    async def load {
        loading = True;
        e = None;
        e = await get_entry(entry_id);
        loading = False;

        if e is None {
            error = "Entry not found";
            return;
        }

        loaded_entry = e;
        title = e.title;
        text = e.text;
    }

    def save_draft {
        title_key = f"journal_draft_title_{entry_id}";
        text_key = f"journal_draft_text_{entry_id}";
        localStorage.setItem(title_key, title);
        localStorage.setItem(text_key, text);
        last_save_time = "Draft saved";
        setTimeout(lambda { last_save_time = ""; }, 2000);
    }

    async def save_changes {
        if not title.strip() {
            error = "Title is required";
            return;
        }
        if not text.strip() {
            error = "Entry text is required";
            return;
        }

        saving = True;
        success: bool = False;
        success = await update_entry(entry_id, title, text);
        saving = False;

        if not success {
            error = "Failed to save changes";
            return;
        }

        title_key = f"journal_draft_title_{entry_id}";
        text_key = f"journal_draft_text_{entry_id}";
        localStorage.removeItem(title_key);
        localStorage.removeItem(text_key);
        nav("/");
    }

    <div>
        {loading and <p>Loading...</p>}
        {not loading and loaded_entry is None and <p style={{ color: "red" }}>{error}</p>}
        {not loading and loaded_entry is not None and <div style={{ maxWidth: "800px", margin: "0 auto" }}>
            <Link to="/" style={{ display: "inline-block", marginBottom: "20px", color: "#007bff", textDecoration: "none" }}>← Back to Journal</Link>

            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Title</label>
                <input type="text" placeholder="Entry title" value={title}
                    onChange={lambda (e: ChangeEvent) { on_title_change(e); }}
                    style={{ display: "block", width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "16px" }}/>
            </div>

            <div style={{ marginBottom: "15px" }}>
                <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Entry</label>
                <textarea placeholder="Write your entry here..." value={text}
                    onChange={lambda (e: ChangeEvent) { on_text_change(e); }}
                    style={{ display: "block", width: "100%", padding: "8px", boxSizing: "border-box", fontSize: "16px", minHeight: "300px", fontFamily: "monospace" }}/>
            </div>

            {last_save_time and <p style={{ color: "#28a745", marginBottom: "10px", fontSize: "14px" }}>{last_save_time}</p>}
            {error and <p style={{ color: "red", marginBottom: "10px" }}>{error}</p>}

            <div>
                <button onClick={lambda { save_changes(); }} disabled={saving} style={{ marginRight: "10px", cursor: "pointer", padding: "8px 15px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px" }}>Save Changes</button>
                <Link to="/" style={{ display: "inline-block", padding: "8px 15px", backgroundColor: "#6c757d", color: "white", textDecoration: "none", borderRadius: "4px" }}>Cancel</Link>
            </div>
        </div>}
    </div>
}
