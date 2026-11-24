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
        if not text.strip() {
            error = "Please enter a question";
            return;
        }
        q: Question | None = None;
        q = await add_question(text);
        if q is None {
            error = "Failed to create question";
            return;
        }
        error = "";
        text = "";
        await load();
    }

    <div>
        <h1>Ask a Question</h1>

        <form onSubmit={ask} style={{"marginBottom": "2rem"}}>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="What would you like to learn about?"
                style={{"display": "block", "width": "100%", "padding": "1rem", "marginBottom": "1rem", "minHeight": "100px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "system-ui", "fontSize": "1rem"}}/>
            <button type="submit" style={{"padding": "0.75rem 2rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "1rem"}}>
                Ask StudyStream
            </button>
        </form>

        {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}

        <h2>Your Questions</h2>
        {len(questions) == 0 and <p>No questions yet. Ask one above!</p>}
        {len(questions) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
            {[
                <li key={jid(q)} style={{"marginBottom": "1rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "borderLeft": "4px solid #0066cc", "borderRadius": "4px"}}>
                    <Link to={"/question/" + jid(q)} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "1.1rem", "fontWeight": "500"}}>
                        {q.text}
                    </Link>
                    <p style={{"margin": "0.5rem 0 0 0", "color": "#666", "fontSize": "0.9rem"}}>
                        {q.answer_text and "✓ Answered" or "Waiting..."}
                    </p>
                </li>
                for q in reversed(questions)
            ]}
        </ul>}
    </div>
}
