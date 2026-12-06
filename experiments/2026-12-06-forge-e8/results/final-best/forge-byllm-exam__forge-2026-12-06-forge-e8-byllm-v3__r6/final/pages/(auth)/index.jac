import from store { Feedback, add_feedback, list_feedback, remove_feedback }

def:pub HomePage -> JsxPage {
    has feedbackList: list[Feedback] = [];
    has inputText: str = "";
    has isLoading: bool = False;
    has error: str = "";
    has success: str = "";

    can with entry { load(); }

    async def load {
        feedbackList = await list_feedback();
    }

    async def addFeedback {
        if not inputText.strip() {
            error = "Please enter feedback";
            return;
        }
        isLoading = True;
        error = "";
        success = "";
        
        result: Feedback | None = None;
        result = await add_feedback(inputText);
        
        isLoading = False;
        if result is None {
            error = "Failed to add feedback";
            return;
        }
        
        success = "Feedback added!";
        inputText = "";
        await load();
        setTimeout(lambda { success = ""; }, 3000);
    }

    async def deleteFeedback(id: str) {
        ok: bool = False;
        ok = await remove_feedback(id);
        if ok {
            await load();
        }
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "2rem 1rem" }}>
        <h1 style={{ color: "#2c3e50", marginBottom: "2rem" }}>Customer Feedback Log</h1>
        
        <div style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", marginBottom: "2rem" }}>
            <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>Add Feedback</h2>
            
            <textarea 
                placeholder="Paste customer feedback here..."
                value={inputText}
                onChange={lambda (e: ChangeEvent) { inputText = e.target.value; }}
                style={{ width: "100%", minHeight: "120px", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", boxSizing: "border-box", fontFamily: "monospace" }}
            />
            
            {error and <p style={{ color: "#e74c3c", marginTop: "0.5rem" }}>{error}</p>}
            {success and <p style={{ color: "#27ae60", marginTop: "0.5rem" }}>{success}</p>}
            
            <button 
                onClick={lambda { addFeedback(); }}
                disabled={isLoading}
                style={{ marginTop: "1rem", padding: "0.75rem 1.5rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold", fontSize: "1rem" }}
            >
                {isLoading and "Analyzing..."} {not isLoading and "Analyze Feedback"}
            </button>
        </div>

        <div>
            <h2 style={{ color: "#2c3e50", marginBottom: "1rem" }}>Log ({len(feedbackList)} entries)</h2>
            {len(feedbackList) == 0 and <p style={{ color: "#7f8c8d", textAlign: "center", padding: "2rem" }}>No feedback yet. Start by adding some above.</p>}
            
            {[
                <div key={jid(f)} style={{ backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 10px rgba(0,0,0,0.1)", marginBottom: "1rem" }}>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "1rem" }}>
                        <div>
                            <h3 style={{ color: "#2c3e50", margin: "0 0 0.5rem 0" }}>{f.subject}</h3>
                            <span style={{ display: "inline-block", padding: "0.25rem 0.75rem", backgroundColor: f.tone == "positive" and "#27ae60" or f.tone == "negative" and "#e74c3c" or "#95a5a6", color: "white", borderRadius: "20px", fontSize: "0.85rem", fontWeight: "bold" }}>{f.tone}</span>
                        </div>
                        <button 
                            onClick={lambda { deleteFeedback(jid(f)); }}
                            style={{ padding: "0.5rem 1rem", backgroundColor: "#ecf0f1", color: "#e74c3c", border: "1px solid #e74c3c", borderRadius: "4px", cursor: "pointer", fontSize: "0.9rem" }}
                        >
                            Delete
                        </button>
                    </div>
                    
                    <div style={{ marginBottom: "1rem" }}>
                        <p style={{ color: "#7f8c8d", fontSize: "0.9rem", margin: "0.5rem 0", fontStyle: "italic" }}>Key points:</p>
                        <ul style={{ color: "#2c3e50", marginTop: "0.5rem", paddingLeft: "1.5rem" }}>
                            {[<li key={point}>{point}</li> for point in f.bullets]}
                        </ul>
                    </div>
                    
                    <details style={{ marginTop: "1rem" }}>
                        <summary style={{ color: "#3498db", cursor: "pointer", fontWeight: "bold" }}>View original</summary>
                        <p style={{ color: "#7f8c8d", marginTop: "0.5rem", padding: "0.75rem", backgroundColor: "#ecf0f1", borderRadius: "4px", fontFamily: "monospace", fontSize: "0.9rem", whiteSpace: "pre-wrap", wordBreak: "break-word" }}>{f.original}</p>
                    </details>
                </div>
                for f in reversed(feedbackList)
            ]}
        </div>
    </div>
}
