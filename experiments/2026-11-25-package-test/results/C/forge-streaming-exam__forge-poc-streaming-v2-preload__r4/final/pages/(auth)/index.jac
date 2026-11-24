import from "@jac/runtime" { Link }
import from store { Question, add_question, list_questions }

def:pub Index -> JsxPage {
    has questions: list[Question] = [],
        input_text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() {
            error = "Please enter a question";
            return;
        }
        error = "";
        made: Question | None = None;
        made = await add_question(input_text.strip());
        if made is None {
            error = "Failed to create question";
            return;
        }
        input_text = "";
        await load();
    }

    <div class="container">
        <div class="card">
            <h2>Ask a Question</h2>
            <form onSubmit={ask}>
                <textarea
                    placeholder="What would you like to learn about?"
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}/>
                <button type="submit" class="btn-success">
                    Get Answer
                </button>
            </form>
            {error and <p class="error">{error}</p>}
        </div>

        <div>
            <h2>Your Questions</h2>
            {len(questions) == 0 and <p class="text-muted">No questions yet. Ask one above to get started!</p>}
            <ul class="question-list">
                {[
                    <li key={jid(q)}>
                        <Link to={f"/question/{jid(q)}"} class="question-item">
                            <div class="question-text">{q.text}</div>
                            <div class="question-status">
                                {q.answer and "✓ Answered" or "⏳ Waiting"}
                            </div>
                        </Link>
                    </li>
                    for q in questions
                ]}
            </ul>
        </div>
    </div>
}
