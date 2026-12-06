import from "@jac/runtime" { Link }
import from types { Feedback }
import from store { list_feedback, remove_feedback }

def:pub Logs -> JsxPage {
    has feedbacks: list[Feedback] = [],
        filter: str = "ALL";

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedback();
        feedbacks.reverse();
    }

    async def delete_feedback(id: str) {
        await remove_feedback(id);
        await load();
    }

    def get_color(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#4CAF50"; }
        if sentiment == "NEGATIVE" { return "#d32f2f"; }
        return "#FF9800";
    }

    filtered = [
        f for f in feedbacks
        if filter == "ALL" or (filter == "POSITIVE" and f.sentiment == "POSITIVE")
            or (filter == "NEGATIVE" and f.sentiment == "NEGATIVE")
            or (filter == "NEUTRAL" and f.sentiment == "NEUTRAL")
    ];

    <div style={{ maxWidth: "900px", margin: "0 auto" }}>
        <div style={{ display: "flex", gap: "1rem", marginBottom: "2rem" }}>
            <Link to="/" style={{ padding: "0.5rem 1rem", backgroundColor: "#555", color: "white", textDecoration: "none", borderRadius: "4px" }}>Submit Feedback</Link>
            <Link to="/logs" style={{ padding: "0.5rem 1rem", backgroundColor: "#2196F3", color: "white", textDecoration: "none", borderRadius: "4px" }}>View All Feedback</Link>
        </div>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2>Feedback Log ({len(filtered)} total)</h2>
            <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1.5rem" }}>
                <button
                    onClick={lambda { filter = "ALL"; }}
                    style={{ padding: "0.5rem 1rem", backgroundColor: "#2196F3" if filter == "ALL" else "#ddd", color: "white" if filter == "ALL" else "#333", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >All</button>
                <button
                    onClick={lambda { filter = "POSITIVE"; }}
                    style={{ padding: "0.5rem 1rem", backgroundColor: "#4CAF50" if filter == "POSITIVE" else "#ddd", color: "white" if filter == "POSITIVE" else "#333", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >Positive</button>
                <button
                    onClick={lambda { filter = "NEGATIVE"; }}
                    style={{ padding: "0.5rem 1rem", backgroundColor: "#d32f2f" if filter == "NEGATIVE" else "#ddd", color: "white" if filter == "NEGATIVE" else "#333", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >Negative</button>
                <button
                    onClick={lambda { filter = "NEUTRAL"; }}
                    style={{ padding: "0.5rem 1rem", backgroundColor: "#FF9800" if filter == "NEUTRAL" else "#ddd", color: "white" if filter == "NEUTRAL" else "#333", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >Neutral</button>
            </div>
            {len(filtered) == 0 and <p style={{ color: "#999" }}>No feedback yet.</p>}
            {[
                <div key={jid(f)} style={{ borderLeft: "4px solid " + get_color(f.sentiment), padding: "1rem", marginBottom: "1rem", backgroundColor: "#fafafa", borderRadius: "4px" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "0.5rem" }}>
                        <div>
                            <h3 style={{ margin: "0 0 0.5rem 0" }}>{f.subject}</h3>
                            <p style={{ margin: "0", color: "#666", fontSize: "0.85rem" }}>Sentiment: <span style={{ fontWeight: "bold", color: get_color(f.sentiment) }}>{f.sentiment}</span></p>
                        </div>
                        <button
                            onClick={lambda { delete_feedback(jid(f)); }}
                            style={{ padding: "0.25rem 0.75rem", backgroundColor: "#e0e0e0", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "0.85rem" }}
                        >Delete</button>
                    </div>
                    <div style={{ marginBottom: "0.75rem" }}>
                        <p style={{ margin: "0.5rem 0 0 0", fontWeight: "bold", fontSize: "0.9rem" }}>Key Points:</p>
                        <ul style={{ margin: "0.25rem 0 0 1.5rem", paddingLeft: "0" }}>
                            {[
                                <li key={p} style={{ margin: "0.25rem 0", fontSize: "0.9rem" }}>{p}</li>
                                for p in f.points
                            ]}
                        </ul>
                    </div>
                    <details style={{ cursor: "pointer" }}>
                        <summary style={{ fontSize: "0.85rem", color: "#2196F3", fontWeight: "bold" }}>View Original Message</summary>
                        <p style={{ margin: "0.5rem 0 0 0", fontSize: "0.85rem", color: "#666", fontFamily: "monospace", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{f.text}</p>
                    </details>
                </div>
                for f in filtered
            ]}
        </div>
    </div>
}
