import from "@jac/runtime" { useState, useRef, useEffect }
import from store { Question, add_question, save_answer, ListQuestions, get_question }
import from api { ask_question }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        question_text: str = "",
        active_q_id: str | None = None,
        answer_text: str = "",
        is_loading: bool = False,
        current_q_id: str = "",
        current_question: str = "";

    can with entry { load_questions(); }

    async def load_questions {
        res = root spawn ListQuestions();
        questions = list(reversed(res.reports));
    }

    async def ask_question_handler(e: FormEvent) {
        e.preventDefault();
        if not question_text.strip() {
            return;
        }

        made: Question | None = None;
        made = await add_question(question_text);
        if made is None {
            return;
        }

        q_id = jid(made);
        active_q_id = q_id;
        is_loading = True;
        answer_text = "Connecting to AI...";
        current_q_id = q_id;
        current_question = question_text;
        question_text = "";

        await get_response(q_id, current_question);
    }

    async def get_response(q_id: str, q_text: str) {
        response = await ask_question(q_text);
        if active_q_id == q_id {
            answer_text = response;
            await save_answer(q_id, response);
            is_loading = False;
        }
    }

    def view_question(q: Question) {
        active_q_id = jid(q);
        answer_text = q.answer;
        is_loading = False;
    }

    def close_view {
        active_q_id = None;
        answer_text = "";
    }

    <div style={{"padding": "2rem", "maxWidth": "1200px", "margin": "0 auto", "display": "grid", "gridTemplateColumns": "1fr 2fr", "gap": "2rem", "minHeight": "calc(100vh - 60px)", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"backgroundColor": "#f9f9f9", "borderRadius": "8px", "padding": "1.5rem", "borderRight": "1px solid #eee"}}>
            <h2 style={{"marginTop": "0", "fontSize": "1.3rem"}}>Question History</h2>
            {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet. Ask your first question!</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "0.75rem"}}>
                {[
                    <div
                        key={jid(q)}
                        onClick={lambda { view_question(q); }}
                        style={{"padding": "0.75rem", "backgroundColor": "white", "border": f"2px solid {'#007bff' if active_q_id == jid(q) else '#ddd'}", "borderRadius": "4px", "cursor": "pointer", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}
                        onMouseEnter={lambda (e: MouseEvent) { e.currentTarget.style.backgroundColor = "#f0f0f0"; } }
                        onMouseLeave={lambda (e: MouseEvent) { e.currentTarget.style.backgroundColor = "white"; } }
                    >
                        {q.text[:50] + "..." if len(q.text) > 50 else q.text}
                    </div>
                    for q in questions
                ]}
            </div>
        </div>

        <div style={{"display": "flex", "flexDirection": "column"}}>
            {active_q_id is None and <div>
                <h2 style={{"marginBottom": "1.5rem"}}>Ask a Question</h2>
                <form onSubmit={ask_question_handler} style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                    <textarea
                        placeholder="Ask anything you'd like help understanding..."
                        value={question_text}
                        onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                        disabled={is_loading}
                        style={{"width": "100%", "minHeight": "120px", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "resize": "vertical"}}
                    />
                    <button
                        type="submit"
                        disabled={is_loading or not question_text.strip()}
                        style={{"padding": "0.75rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
                    >
                        {"Getting response..." if is_loading else "Ask"}
                    </button>
                </form>
            </div>}
            {active_q_id is not None and <div>
                <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "1rem"}}>
                    <h2 style={{"margin": "0"}}>Answer</h2>
                    <button
                        onClick={close_view}
                        style={{"padding": "0.5rem 1rem", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                    >
                        Close
                    </button>
                </div>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "1.5rem", "borderRadius": "8px", "minHeight": "300px", "maxHeight": "600px", "overflow": "auto", "borderLeft": "4px solid #007bff", "whiteSpace": "preWrap", "lineHeight": "1.6", "color": "#333"}}>
                    {answer_text}
                </div>
            </div>}
        </div>
    </div>
}
