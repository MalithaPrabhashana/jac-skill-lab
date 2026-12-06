import from "@jac/runtime" { useNavigate }
import from store { Entry, add_entry, list_entries, delete_entry }

def:pub HomePage -> JsxPage {
    has entries: list[Entry] = [],
        draft: str = "",
        error: str = "",
        success: str = "";

    nav = useNavigate();

    can with entry {
        load_draft();
        load();
    }

    async def load {
        entries = await list_entries();
    }

    def load_draft {
        stored: str | None = None;
        stored = localStorage.getItem("journal_draft");
        if stored is not None {
            draft = stored;
        }
    }

    def save_draft {
        localStorage.setItem("journal_draft", draft);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not draft.strip() {
            error = "Please write something";
            return;
        }
        error = "";
        ts: int = int(Date.now() / 1000.0);
        made: Entry | None = None;
        made = await add_entry(draft, ts);
        if made is None {
            error = "Failed to save entry";
            return;
        }
        success = "Entry saved!";
        draft = "";
        save_draft();
        setTimeout(lambda { success = ""; }, 2000);
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_entry(id);
        if ok {
            await load();
        }
    }

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <form onSubmit={add} style={{ marginBottom: "30px" }}>
            <textarea
                placeholder="Write your entry here... It will be saved as draft as you type."
                value={draft}
                onChange={lambda (e: ChangeEvent) {
                    draft = e.target.value;
                    save_draft();
                }}
                style={{
                    width: "100%",
                    minHeight: "150px",
                    padding: "12px",
                    fontSize: "16px",
                    fontFamily: "inherit",
                    borderRadius: "4px",
                    border: "1px solid #ccc"
                }}/>
            <div style={{ display: "flex", gap: "8px", marginTop: "12px" }}>
                <button type="submit"
                    style={{ padding: "10px 20px", cursor: "pointer", fontSize: "16px" }}>
                    Save Entry
                </button>
                {error and <span style={{ color: "red", alignSelf: "center" }}>{error}</span>}
                {success and <span style={{ color: "green", alignSelf: "center" }}>{success}</span>}
            </div>
        </form>

        <div>
            <h2>Past Entries ({len(entries)})</h2>
            {entries and <ul style={{ listStyle: "none", padding: 0 }}>
                {[
                    <li key={jid(e)} style={{
                        marginBottom: "16px",
                        padding: "12px",
                        borderRadius: "4px",
                        backgroundColor: "#f5f5f5",
                        border: "1px solid #e0e0e0"
                    }}>
                        <div style={{ marginBottom: "8px", fontSize: "14px", color: "#666" }}>
                            {format_date(e.created)}
                        </div>
                        <p style={{ margin: "8px 0", whiteSpace: "pre-wrap", wordWrap: "break-word" }}>
                            {e.text}
                        </p>
                        <button onClick={lambda { remove(jid(e)); }}
                            style={{
                                padding: "4px 8px",
                                fontSize: "14px",
                                cursor: "pointer",
                                color: "red",
                                border: "1px solid red",
                                borderRadius: "2px",
                                backgroundColor: "white"
                            }}>
                            Delete
                        </button>
                    </li>
                    for e in entries
                ]}
            </ul>}
            {not entries and <p style={{ color: "#999" }}>No entries yet. Start writing!</p>}
        </div>
    </div>
}

def format_date(ts: int) -> str {
    d = Date(ts * 1000);
    month_idx: int = int(d.getMonth());
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    month: str = months[month_idx];
    date: int = int(d.getDate());
    year: int = int(d.getFullYear());
    hours: int = int(d.getHours());
    minutes: int = int(d.getMinutes());
    am_pm: str = "AM" if hours < 12 else "PM";
    hours = hours % 12;
    if hours == 0 { hours = 12; }
    min_str: str = f"{minutes:02d}";
    return f"{month} {date}, {year} at {hours}:{min_str} {am_pm}";
}
