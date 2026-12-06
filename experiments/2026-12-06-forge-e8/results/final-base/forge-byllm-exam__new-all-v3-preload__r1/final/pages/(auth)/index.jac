import from "@jac/runtime" { Link }
import from store { add_feedback }

def:pub Home -> JsxPage {
    has text: str = "",
        error: str = "",
        success: str = "",
        isLoading: bool = False;

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        isLoading = True;
        error = "";
        success = "";
        result = await add_feedback(text);
        isLoading = False;
        if result is None {
            error = "Failed to analyze feedback";
            return;
        }
        success = "Feedback added successfully!";
        text = "";
        setTimeout(lambda { success = ""; }, 3000);
    }

    btnBg = "#ccc" if isLoading else "#4CAF50";
    btnCursor = "not-allowed" if isLoading else "pointer";
    btnText = "Analyzing..." if isLoading else "Analyze Feedback";

    <div style={{ maxWidth: "800px", margin: "0 auto" }}>
        <div style={{ display: "flex", gap: "1rem", marginBottom: "2rem" }}>
            <Link to="/" style={{ padding: "0.5rem 1rem", backgroundColor: "#2196F3", color: "white", textDecoration: "none", borderRadius: "4px" }}>Submit Feedback</Link>
            <Link to="/logs" style={{ padding: "0.5rem 1rem", backgroundColor: "#555", color: "white", textDecoration: "none", borderRadius: "4px" }}>View All Feedback</Link>
        </div>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2>Submit Customer Feedback</h2>
            <p style={{ color: "#666", marginBottom: "1.5rem" }}>Paste in a customer email or message below. We'll analyze it and extract key information.</p>
            <form onSubmit={submit} style={{ display: "flex", flexDirection: "column", gap: "1rem" }}>
                <textarea
                    placeholder="Paste customer feedback here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", minHeight: "150px", fontFamily: "monospace" }}
                />
                {error and <p style={{ color: "#d32f2f", margin: "0" }}>{error}</p>}
                {success and <p style={{ color: "#4CAF50", margin: "0" }}>{success}</p>}
                <button
                    type="submit"
                    disabled={isLoading}
                    style={{ padding: "0.75rem", backgroundColor: btnBg, color: "white", border: "none", borderRadius: "4px", cursor: btnCursor, fontSize: "1rem", fontWeight: "bold" }}
                >{btnText}</button>
            </form>
        </div>
    </div>
}
