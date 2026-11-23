import from "@jac/runtime" { Link, useNavigate }
import from store { QuestionSummary, ask_question, list_questions }

def:pub QuestionsPage -> JsxPage {
    has questions: list[QuestionSummary] = [],
        text: str = "",
        error: str = "";

    nav = useNavigate();

    can with entry {
        load();
    }

    async def load {
        questions = await list_questions();
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        clean = text.strip();
        if clean == "" {
            error = "Type a question first";
            return;
        }
        qid: str | None = None;
        qid = await ask_question(clean);
        if qid is None {
            error = "Could not add that question";
            return;
        }
        error = "";
        text = "";
        nav(f"/questions/{qid}");
    }

    <div>
        <h1>Ask a question</h1>
        <form onSubmit={ask}>
            <textarea
                value={text}
                placeholder="What do you want explained?"
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {<p>{error}</p> if error else None}
        <h2>My questions</h2>
        <ul>
            {[<li key={q.id}><Link to={f"/questions/{q.id}"}>{q.text}</Link></li> for q in questions]}
        </ul>
    </div>
}
