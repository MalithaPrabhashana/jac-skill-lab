import from "@jac/runtime" { Link }
import from store { ask, list_questions, get_answer, Question }

def:pub Home -> JsxPage {
    has questions: list[Question] = [];
    has question_text: str = "";
    has streaming: bool = False;
    has streamed_answer: str = "";
    has error: str = "";

    async def load_questions {
        questions = await list_questions();
    }

    can with entry { load_questions(); }

    async def ask_question {
        if not question_text.strip() {
            error = "Please enter a question";
            return;
        }

        q: Question | None = None;
        q = await ask(question_text);
        if q is None {
            error = "Failed to create question";
            return;
        }

        question_text = "";
        error = "";
        streamed_answer = "";
        streaming = True;

        full_answer: str = await get_answer(jid(q));
        streamed_answer = full_answer;

        streaming = False;
        await load_questions();
    }

    def stop_streaming {
        streaming = False;
    }

    <div>
        <h2>Ask a Question</h2>
        <div style={{"marginBottom": "20px"}}>
            <textarea placeholder="What would you like to learn about?" value={question_text}
                onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "12px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "system-ui", "fontSize": "14px", "boxSizing": "border-box", "minHeight": "80px"}}/>
            {streaming and (
                <button disabled={True}
                    style={{"padding": "10px 20px", "backgroundColor": "#ccc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "default", "fontSize": "16px", "fontWeight": "bold"}}>
                    ⏳ Streaming...
                </button>
            )}
            {not streaming and (
                <button onClick={lambda { ask_question(); }}
                    style={{"padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "fontWeight": "bold"}}>
                    🎯 Ask
                </button>
            )}
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        {(streaming or streamed_answer) and (
            <div style={{"marginBottom": "20px"}}>
                <h3>Answer</h3>
                <div style={{"backgroundColor": "#f5f5f5", "border": "1px solid #ddd", "borderRadius": "4px", "padding": "15px", "lineHeight": "1.6"}}>
                    <p>{streamed_answer or "(streaming...)"}</p>
                </div>
                {streaming and (
                    <button onClick={lambda { stop_streaming(); }}
                        style={{"marginTop": "10px", "padding": "8px 16px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        ⏹ Stop
                    </button>
                )}
            </div>
        )}

        <h3>Your Questions ({len(questions)})</h3>
        {questions and (
            <div>
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "12px"}}>
                    {[
                        <div key={jid(q)} style={{"backgroundColor": "#f9f9f9", "border": "1px solid #ddd", "borderRadius": "4px", "padding": "15px", "cursor": "pointer", "hover": {"backgroundColor": "#f0f0f0"}}}>
                            <Link to={"/questions/" + jid(q)} style={{"textDecoration": "none", "color": "#0066cc"}}>
                                <div style={{"fontWeight": "bold", "marginBottom": "8px"}}>{q.text[0:60] + ("..." if len(q.text) > 60 else "")}</div>
                                <div style={{"fontSize": "12px", "color": "#666"}}>{q.answer and "✓ Answered" or "⏳ Pending"}</div>
                            </Link>
                        </div>
                        for q in questions
                    ]}
                </div>
            </div>
        )}
        {not questions and <p style={{"color": "#666"}}>No questions yet. Ask one above to get started!</p>}
    </div>
}
