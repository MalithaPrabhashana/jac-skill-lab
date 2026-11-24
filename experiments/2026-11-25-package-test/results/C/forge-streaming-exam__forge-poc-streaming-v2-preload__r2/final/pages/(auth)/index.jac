import from "@jac/runtime" { Link }
import from store { Question, add_question, list_questions }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        made: Question | None = None;
        made = await add_question(text);
        if made is None {
            error = "Please enter a question";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    <div>
        <h2>Ask a Question</h2>
        <form onSubmit={ask} style={{"marginBottom": "20px"}}>
            <textarea placeholder="What would you like to know?"
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"display": "block", "width": "100%", "minHeight": "60px", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box", "fontFamily": "inherit"}}/>
            <button type="submit"
                style={{"padding": "8px 15px", "cursor": "pointer"}}>
                Ask
            </button>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}

        <h2>Your Questions</h2>
        {questions and len(questions) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(q)} style={{"padding": "10px", "marginBottom": "10px", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                    <Link to={"/question/" + jid(q)}
                        style={{"color": "#0066cc", "textDecoration": "none"}}>
                        {q.text}
                    </Link>
                </li>
                for q in questions
            ]}
        </ul>}
        {not questions or len(questions) == 0 and <p>No questions yet. Ask one above!</p>}
    </div>
}
