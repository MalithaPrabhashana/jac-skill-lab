import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Question, get_question }
import from ai { stream_answer_to_question }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        answer_text: str = "",
        is_streaming: bool = False;

    params = useParams();
    question_id: str = params["id"];
    nav = useNavigate();

    can with [question_id] entry { load(); }

    async def load {
        q: Question | None = None;
        q = await get_question(question_id);
        question = q;
        if q {
            answer_text = q.answer_text;
            is_streaming = q.is_streaming;
        }
    }

    async def generate_answer {
        is_streaming = True;
        answer_text = "";
        await stream_answer_to_question(question_id, question.question_text if question else "");
        await load();
    }

    async def stop_generating {
        is_streaming = False;
    }

    <div>
        <Link to="/" style={{ textDecoration: "none", color: "#0066cc", marginBottom: "1rem", display: "inline-block" }}>← Back to questions</Link>

        {question and <div>
            <h2>{question.question_text}</h2>
            
            <div style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "8px", background: "#f9f9f9", minHeight: "100px", marginBottom: "1rem", whiteSpace: "pre-wrap", wordWrap: "break-word", lineHeight: "1.6" }}>
                {answer_text if answer_text else <AnswerPlaceholder is_streaming={is_streaming}/>}
            </div>

            <div style={{ display: "flex", gap: "0.5rem" }}>
                {not is_streaming and not answer_text and <button
                    onClick={lambda { generate_answer(); }}
                    style={{ padding: "0.75rem 1.5rem", background: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
                >
                    Generate Answer
                </button>}
                
                {is_streaming and <button
                    onClick={lambda { stop_generating(); }}
                    style={{ padding: "0.75rem 1.5rem", background: "#ff6600", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
                >
                    Stop
                </button>}
                
                {answer_text and not is_streaming and <div style={{ color: "#666", padding: "0.75rem" }}>
                    ✓ Answer complete
                </div>}
            </div>
        </div>}

        {not question and <p>Question not found.</p>}
    </div>
}

def AnswerPlaceholder(is_streaming: bool) -> JsxElement {
    if is_streaming {
        return <span>🔄 Generating answer...</span>;
    }
    return <span style={{ color: "#999" }}>No answer yet</span>;
}
