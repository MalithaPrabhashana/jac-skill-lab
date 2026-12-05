import from "@jac/runtime" { Link }

def:pub StudyHelper -> JsxPage {
    has question: str = "";
    has current_answer: str = "";
    has is_loading: bool = False;
    has history: any = [];

    can with [] entry { load_history(); }

    async def load_history {
        h = await get_history();
        history = h;
    }

    async def ask_question {
        if not question.strip() {
            return;
        }

        is_loading = True;
        current_answer = "Getting answer from AI...";

        try {
            q_id = await save_question(question);
            current_answer = "AI is thinking about this question. Real streaming coming soon!";
            question = "";
            await load_history();
        } except Exception as e {
            current_answer = f"Error: {str(e)}";
        } finally {
            is_loading = False;
        }
    }

    button_text: str = "Loading..." if is_loading else "Get Answer";

    <div style={{ display: "flex", height: "100%", background: "#f8f9fa", fontFamily: "system-ui, sans-serif" }}>
        <div style={{ width: "280px", background: "white", borderRight: "1px solid #ddd", padding: "1rem", overflowY: "auto" }}>
            <h2 style={{ fontSize: "1rem", fontWeight: "bold", marginBottom: "1rem", color: "#2c3e50" }}>History</h2>
            {len(history) == 0 and <p style={{ color: "#999", fontSize: "0.9rem" }}>No questions yet.</p>}
        </div>

        <div style={{ flex: "1", display: "flex", flexDirection: "column", padding: "2rem", overflowY: "auto" }}>
            <div style={{ maxWidth: "900px", width: "100%", margin: "0 auto" }}>
                <h1 style={{ color: "#2c3e50", marginBottom: "0.5rem" }}>Study Helper</h1>
                <p style={{ color: "#7f8c8d", marginBottom: "2rem" }}>Ask anything, get instant AI-powered answers</p>

                <div style={{ background: "white", borderRadius: "8px", padding: "1.5rem", marginBottom: "2rem" }}>
                    <textarea
                        placeholder="What would you like to know?"
                        value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        disabled={is_loading}
                        style={{ width: "100%", minHeight: "100px", padding: "1rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem", resize: "vertical", boxSizing: "border-box" }}/>

                    <div style={{ display: "flex", gap: "0.5rem", marginTop: "1rem" }}>
                        <button onClick={lambda { ask_question(); }} disabled={is_loading}
                            style={{ padding: "0.75rem 2rem", background: "#3498db", color: "white", border: "none", borderRadius: "4px", fontSize: "1rem", fontWeight: "bold", cursor: "pointer" }}>
                            {button_text}
                        </button>
                    </div>
                </div>

                {current_answer and <div style={{ background: "white", borderRadius: "8px", padding: "1.5rem" }}>
                    <h2 style={{ fontSize: "0.9rem", fontWeight: "bold", color: "#7f8c8d", marginBottom: "1rem" }}>Answer</h2>
                    <div style={{ color: "#2c3e50", lineHeight: "1.6", whiteSpace: "preWrap" }}>
                        {current_answer}
                    </div>
                </div>}
            </div>
        </div>
    </div>
}
