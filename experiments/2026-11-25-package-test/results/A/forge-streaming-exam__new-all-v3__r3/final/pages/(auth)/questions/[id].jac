import from "@jac/runtime" { Link, useParams }
import from store { Question, get_question, stop_streaming }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        refreshCount: int = 0;

    params = useParams();
    questionId: str = params["id"];

    can with [questionId, refreshCount] entry { load(); }

    async def load {
        question = await get_question(questionId);
    }

    async def stopStreaming {
        success: bool = False;
        success = await stop_streaming(questionId);
        if success {
            refreshCount = refreshCount + 1;
        }
    }

    async def refresh {
        refreshCount = refreshCount + 1;
    }

    <div style={{ maxWidth: "900px", margin: "0 auto", padding: "2rem" }}>
        <Link to="/" style={{
            color: "#3498db",
            textDecoration: "none",
            marginBottom: "1.5rem",
            display: "inline-block",
            fontSize: "0.95rem"
        }}>
            ← Back to questions
        </Link>

        {question and <div style={{
            backgroundColor: "white",
            padding: "2rem",
            borderRadius: "8px",
            boxShadow: "0 2px 8px rgba(0,0,0,0.1)"
        }}>
            <h1 style={{ color: "#2c3e50", marginBottom: "1rem", wordBreak: "break-word" }}>
                {question.text}
            </h1>

            <div style={{ marginBottom: "1.5rem", paddingBottom: "1rem", borderBottom: "1px solid #ecf0f1" }}>
                {question.is_streaming and <div style={{
                    display: "flex",
                    alignItems: "center",
                    gap: "0.5rem",
                    color: "#27ae60",
                    fontWeight: "bold"
                }}>
                    <span style={{ display: "inline-block", animation: "spin 1s linear infinite" }}>⚙</span>
                    Streaming answer...
                </div>}
                {not question.is_streaming and len(question.answer) > 0 and <div style={{
                    color: "#27ae60",
                    fontWeight: "bold"
                }}>
                    ✓ Answer complete
                </div>}
                {not question.is_streaming and len(question.answer) == 0 and <div style={{
                    color: "#e74c3c",
                    fontWeight: "bold"
                }}>
                    ✗ No answer
                </div>}
            </div>

            <div style={{
                backgroundColor: "#f9f9f9",
                padding: "1.5rem",
                borderRadius: "4px",
                border: "1px solid #ecf0f1",
                minHeight: "200px",
                lineHeight: "1.6",
                whiteSpace: "pre-wrap",
                wordWrap: "break-word",
                fontFamily: "inherit"
            }}>
                {question.answer or "Waiting for answer..."}
            </div>

            <div style={{ marginTop: "1.5rem", display: "flex", gap: "0.5rem" }}>
                {question.is_streaming and <button onClick={stopStreaming}
                    style={{
                        backgroundColor: "#e74c3c",
                        color: "white",
                        border: "none",
                        padding: "0.75rem 1.5rem",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem",
                        fontWeight: "bold"
                    }}>
                    Stop
                </button>}
                <button onClick={refresh}
                    style={{
                        backgroundColor: "#95a5a6",
                        color: "white",
                        border: "none",
                        padding: "0.75rem 1.5rem",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem",
                        fontWeight: "bold"
                    }}>
                    Refresh
                </button>
            </div>

            <style>
                {"@keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }"}
            </style>
        </div>}

        {not question and <div style={{
            backgroundColor: "white",
            padding: "2rem",
            borderRadius: "8px",
            textAlign: "center",
            color: "#7f8c8d"
        }}>
            Question not found
        </div>}
    </div>
}
