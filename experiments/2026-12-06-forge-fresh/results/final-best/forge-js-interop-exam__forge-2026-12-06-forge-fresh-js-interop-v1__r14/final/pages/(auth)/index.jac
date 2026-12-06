import from "@jac/runtime" { Link, useNavigate }
import from store { Entry, list_entries, delete_entry }

def:pub IndexPage -> JsxPage {
    has entries: list[Entry] = [],
        deleting: bool = False;

    can with entry { load(); }

    async def load {
        entries = await list_entries();
    }

    async def remove(entry_id: str) {
        deleting = True;
        await delete_entry(entry_id);
        await load();
        deleting = False;
    }

    def format_date(ts: float) -> str {
        d = Date(ts * 1000);
        opts: dict[str, str] = {"year": "numeric", "month": "long", "day": "numeric"};
        return d.toLocaleDateString("en-US", opts);
    }

    <div>
        <h1>My Journal</h1>
        <Link to="/new" style={{ display: "inline-block", marginBottom: "20px", padding: "8px 15px", backgroundColor: "#007bff", color: "white", textDecoration: "none", borderRadius: "4px", cursor: "pointer" }}>+ New Entry</Link>

        {len(entries) == 0 and <p style={{ marginTop: "30px", color: "#666" }}>No entries yet. <Link to="/new">Create your first entry</Link>.</p>}

        {len(entries) > 0 and <ul style={{ listStyle: "none", padding: "0", marginTop: "20px" }}>
            {[
                <li key={e.id} style={{ marginBottom: "15px", padding: "15px", border: "1px solid #ddd", borderRadius: "4px" }}>
                    <Link to={f"/{e.id}"} style={{ textDecoration: "none", color: "#007bff" }}>
                        <h3 style={{ margin: "0 0 5px 0" }}>{e.title}</h3>
                    </Link>
                    <p style={{ margin: "0 0 10px 0", color: "#666", fontSize: "14px" }}>{format_date(e.created_at)}</p>
                    <button onClick={lambda { remove(e.id); }} disabled={deleting} style={{ cursor: "pointer", padding: "5px 10px", backgroundColor: "#dc3545", color: "white", border: "none", borderRadius: "4px" }}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>}
    </div>
}
