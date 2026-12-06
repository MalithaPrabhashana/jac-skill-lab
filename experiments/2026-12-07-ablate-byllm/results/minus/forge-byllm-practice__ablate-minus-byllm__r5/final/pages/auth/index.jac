import from "@jac/runtime" { useNavigate }
import from store { Summary, list_summaries, remove_summary, add_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        input_text: str = "",
        status_msg: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def delete_summary(id: str) {
        ok: bool = False;
        ok = await remove_summary(id);
        if ok {
            await load();
        }
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() {
            status_msg = "Please enter some text";
            return;
        }
        status_msg = "";
        result: Summary | None = None;
        result = await add_summary(input_text);
        if result is None {
            status_msg = "Failed to summarize";
            return;
        }
        input_text = "";
        await load();
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "20px" }}>
        <h1>Briefly</h1>
        <p>Summarize articles and emails quickly</p>
        
        <form onSubmit={handle_submit} style={{ marginBottom: "30px", padding: "20px", background: "#f9f9f9", borderRadius: "8px" }}>
            <textarea value={input_text} onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }} placeholder="Paste your text here..." style={{ width: "100%", minHeight: "150px", padding: "10px", border: "1px solid #ddd", borderRadius: "4px", fontFamily: "inherit", fontSize: "14px", boxSizing: "border-box", resize: "vertical", marginBottom: "10px" }}/>
            <button type="submit" style={{ padding: "10px 20px", background: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "14px" }}>
                Summarize
            </button>
            {status_msg and <p style={{ color: "#d32f2f", marginTop: "10px" }}>{status_msg}</p>}
        </form>
        
        <h2>Your summaries</h2>
        {len(summaries) == 0 and <p>No summaries yet.</p>}
        
        {[
            <div key={jid(s)} style={{ padding: "15px", border: "1px solid #ddd", borderRadius: "8px", marginBottom: "10px" }}>
                <h3>{s.title}</h3>
                <p>Sentiment: {s.sentiment}</p>
                <ul>
                    {[<li key={i}>{point}</li> for (i, point) in enumerate(s.key_points)]}
                </ul>
                <button onClick={lambda { delete_summary(jid(s)); }} style={{ padding: "6px 12px", background: "#ff6b6b", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "12px" }}>Delete</button>
            </div>
            for s in summaries
        ]}
    </div>
}
