import from "@jac/runtime" { Link }
import from store { Question, add_question, get_questions }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        question_text: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await get_questions();
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        if not question_text.strip() {
            error = "Please enter a question";
            return;
        }
        
        q: Question | None = None;
        q = await add_question(question_text);
        
        if q is None {
            error = "Failed to create question";
            return;
        }
        
        error = "";
        question_text = "";
        await load();
    }

    <div>
        <h2>Ask a Question</h2>
        
        <form onSubmit={ask} style={{ marginBottom: "2rem", padding: "1rem", border: "1px solid #ddd", borderRadius: "8px", background: "#fafafa" }}>
            <textarea
                placeholder="What do you want to learn about?"
                value={question_text}
                onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                style={{ width: "100%", padding: "0.75rem", minHeight: "100px", border: "1px solid #ccc", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem", fontFamily: "inherit", marginBottom: "0.75rem" }}
            />
            <button
                type="submit"
                style={{ padding: "0.75rem 1.5rem", background: "#0066cc", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
            >
                Ask
            </button>
        </form>

        {error and <p style={{ color: "red", marginBottom: "1rem" }}>{error}</p>}

        <h2>Your Questions</h2>
        {len(questions) == 0 and <p style={{ color: "#999" }}>No questions yet. Ask one above!</p>}
        
        <div style={{ display: "grid", gap: "1rem" }}>
            {[
                <QuestionCard q={q} key={jid(q)} />
                for q in questions
            ]}
        </div>
    </div>
}

def QuestionCard(q: Question) -> JsxElement {
    q_id = jid(q);
    status_text = "⏳ Getting answer..." if q.is_streaming else ("✓ Answer ready" if q.answer_text else "⏱ Waiting...");
    bg_color = "#fffacd" if q.is_streaming else ("#f0f8ff" if q.answer_text else "#fff");
    q_link = "/question/" + q_id;
    
    <Link to={q_link} style={{ textDecoration: "none" }}>
        <div style={{ padding: "1rem", border: "1px solid #ddd", borderRadius: "8px", background: bg_color, cursor: "pointer", transition: "all 0.2s" }}>
            <p style={{ margin: "0 0 0.5rem 0", fontWeight: "bold", fontSize: "1.05rem", color: "#0066cc" }}>
                {q.question_text}
            </p>
            <p style={{ margin: 0, color: "#666", fontSize: "0.9rem" }}>
                {status_text}
            </p>
            <p style={{ margin: "0.5rem 0 0 0", color: "#999", fontSize: "0.85rem" }}>
                {q.created_at}
            </p>
        </div>
    </Link>
}
