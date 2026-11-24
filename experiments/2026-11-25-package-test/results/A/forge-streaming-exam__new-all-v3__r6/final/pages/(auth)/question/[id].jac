import from "@jac/runtime" { Link, useParams }

def:pub QuestionDetail -> JsxPage {
    has item: any = None;

    params = useParams();
    question_id: str = params["id"];

    can with [question_id] entry { load(); }

    async def load {
        item = await get_question(question_id);
    }

    <div style={{ display: "flex", flexDirection: "column", minHeight: "100vh", background: "#f8f9fa", padding: "2rem", fontFamily: "system-ui, sans-serif" }}>
        <div style={{ maxWidth: "900px", width: "100%", margin: "0 auto" }}>
            <Link to="/" style={{ color: "#3498db", textDecoration: "none", marginBottom: "2rem", display: "inline-block", fontWeight: "bold" }}>← Back to Study Helper</Link>

            {item and <div>
                <div style={{ background: "white", borderRadius: "8px", padding: "2rem", marginBottom: "2rem" }}>
                    <h1 style={{ color: "#2c3e50", fontSize: "1.5rem", marginBottom: "0.5rem" }}>Question</h1>
                    <p style={{ color: "#2c3e50", fontSize: "1.1rem", lineHeight: "1.6", whiteSpace: "preWrap" }}>{item["text"]}</p>
                </div>

                <div style={{ background: "white", borderRadius: "8px", padding: "2rem" }}>
                    <h2 style={{ color: "#2c3e50", fontSize: "1.2rem", marginBottom: "1rem" }}>Answer</h2>
                    <div style={{ color: "#2c3e50", lineHeight: "1.6", whiteSpace: "preWrap", minHeight: "2rem" }}>
                        {item["answer"] if item["answer"] else "Answer not generated yet."}
                    </div>
                </div>
            </div>}

            {not item and <div style={{ background: "white", borderRadius: "8px", padding: "2rem", textAlign: "center", color: "#999" }}>
                <p>Question not found.</p>
            </div>}
        </div>
    </div>
}
