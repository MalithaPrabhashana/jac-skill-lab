import from "@jac/runtime" { Link }
import from store { Question, add_question, list_questions, generate_and_save_answer }

def:pub Home -> JsxPage {
    has questions: list[Question] = [],
        question_text: str = "",
        thinking: bool = False,
        current_answer: str = "",
        current_question_text: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def ask_question {
        if not question_text.strip() { return; }

        thinking = True;
        current_answer = "";
        current_question_text = question_text;
        question_text = "";

        q: Question | None = None;
        q = await add_question(current_question_text);
        if q is None {
            thinking = False;
            return;
        }

        question_id = jid(q);
        answer: str = "";
        answer = await generate_and_save_answer(question_id, current_question_text);
        current_answer = answer;

        await load();
        thinking = False;
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <h1 style={{"marginTop": "0"}}>Study Helper</h1>
        <p style={{"color": "#666"}}>Ask me anything and I'll generate an answer for you. Watch it appear on the page and explore your question history.</p>

        <div style={{"marginBottom": "30px", "backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "8px", "border": "1px solid #ddd"}}>
            <textarea placeholder="Ask a question..." value={question_text}
                onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                disabled={thinking}
                style={{"width": "100%", "height": "100px", "padding": "10px", "fontFamily": "sans-serif", "fontSize": "14px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "resize": "vertical"}}/>
            <button onClick={lambda { ask_question(); }} disabled={thinking}
                style={{"marginTop": "10px", "padding": "10px 20px", "fontSize": "16px", "fontWeight": "bold", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {"Thinking..." if thinking else "Ask"}
            </button>
        </div>

        {current_answer and <div style={{"marginBottom": "30px", "backgroundColor": "#e8f4f8", "border": "2px solid #0066cc", "borderRadius": "8px", "padding": "20px"}}>
            <h3 style={{"marginTop": "0", "color": "#0066cc"}}>Question</h3>
            <p style={{"marginBottom": "15px", "fontStyle": "italic"}}>{current_question_text}</p>
            <h3 style={{"color": "#0066cc"}}>Answer</h3>
            <p style={{"whiteSpace": "pre-wrap", "lineHeight": "1.6", "color": "#333"}}>{current_answer}</p>
        </div>}

        {len(questions) > 0 and <div>
            <h2>Question History</h2>
            <p style={{"fontSize": "14px", "color": "#666"}}>All your previous questions and answers:</p>
            {[
                <div key={jid(q)} style={{"marginBottom": "15px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderLeft": "4px solid #0066cc", "borderRadius": "4px"}}>
                    <p style={{"margin": "0 0 10px 0", "fontWeight": "bold", "fontSize": "15px", "color": "#000"}}>{q.text}</p>
                    {q.answer and <p style={{"margin": "0", "color": "#333", "lineHeight": "1.6", "whiteSpace": "pre-wrap"}}>{q.answer}</p>}
                    {not q.answer and <p style={{"margin": "0", "color": "#999", "fontStyle": "italic"}}>No answer yet...</p>}
                </div>
                for q in questions
            ]}
        </div>}

        {len(questions) == 0 and not current_answer and <div style={{"textAlign": "center", "padding": "60px 20px", "color": "#999"}}>
            <p style={{"fontSize": "16px"}}>Ask your first question to get started!</p>
        </div>}
    </div>
}
