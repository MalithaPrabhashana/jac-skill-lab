import from "@jac/runtime" { Link }
import from store { Question, create_question, list_my_questions }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        newQuestion: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_my_questions();
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        if not newQuestion.strip() {
            error = "Please enter a question";
            return;
        }
        loading = True;
        error = "";
        made: Question | None = None;
        made = await create_question(newQuestion);
        if made is None {
            error = "Failed to create question";
            loading = False;
            return;
        }
        newQuestion = "";
        loading = False;
        await load();
    }

    <div style={{ maxWidth: "1200px", margin: "0 auto", padding: "2rem" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "2rem", minHeight: "80vh" }}>
            <div>
                <div style={{
                    backgroundColor: "white",
                    padding: "2rem",
                    borderRadius: "8px",
                    boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
                }}>
                    <h2 style={{ color: "#2c3e50", marginBottom: "1.5rem" }}>Ask a Question</h2>
                    <form onSubmit={askQuestion}>
                        <textarea placeholder="What would you like to learn about?" value={newQuestion}
                            onChange={lambda (e: ChangeEvent) { newQuestion = e.target.value; }}
                            style={{
                                width: "100%",
                                minHeight: "120px",
                                padding: "1rem",
                                border: "1px solid #ddd",
                                borderRadius: "4px",
                                fontSize: "1rem",
                                fontFamily: "inherit",
                                boxSizing: "border-box",
                                resize: "vertical"
                            }}/>
                        <button type="submit" disabled={loading}
                            style={{
                                width: "100%",
                                marginTop: "1rem",
                                backgroundColor: loading and "#bdc3c7" or "#3498db",
                                color: "white",
                                border: "none",
                                padding: "0.75rem",
                                borderRadius: "4px",
                                cursor: loading and "not-allowed" or "pointer",
                                fontSize: "1rem",
                                fontWeight: "bold"
                            }}>
                            {loading and "Asking..." or "Ask"}
                        </button>
                    </form>
                    {error and <p style={{ color: "#e74c3c", marginTop: "1rem" }}>{error}</p>}
                </div>
            </div>

            <div>
                <div style={{
                    backgroundColor: "white",
                    padding: "2rem",
                    borderRadius: "8px",
                    boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
                }}>
                    <h2 style={{ color: "#2c3e50", marginBottom: "1.5rem" }}>Your Questions</h2>
                    {len(questions) == 0 and <p style={{ color: "#7f8c8d" }}>No questions yet. Ask one to get started!</p>}
                    <div style={{ display: "flex", flexDirection: "column", gap: "0.75rem" }}>
                        {[
                            <Link to={"/questions/" + jid(q)} key={jid(q)}
                                style={{
                                    padding: "1rem",
                                    backgroundColor: "#ecf0f1",
                                    borderRadius: "4px",
                                    textDecoration: "none",
                                    color: "#2c3e50",
                                    border: "1px solid #bdc3c7",
                                    cursor: "pointer",
                                    transition: "all 0.2s",
                                    display: "block"
                                }}
                                onMouseEnter={lambda (e: MouseEvent) { e.target.style.backgroundColor = "#d5dbdb"; }}
                                onMouseLeave={lambda (e: MouseEvent) { e.target.style.backgroundColor = "#ecf0f1"; }}>
                                <div style={{ fontWeight: "bold", marginBottom: "0.25rem" }}>{q.text}</div>
                                <div style={{ fontSize: "0.9rem", color: "#7f8c8d" }}>
                                    {q.is_streaming and "Streaming..." or (len(q.answer) > 0 and "Done" or "No answer yet")}
                                </div>
                            </Link>
                            for q in questions
                        ]}
                    </div>
                </div>
            </div>
        </div>
    </div>
}
