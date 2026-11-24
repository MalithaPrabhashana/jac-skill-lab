import from ai { ask_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False,
        error: str = "";

    async def ask(e: FormEvent) {
        e.preventDefault();
        q: str = question.strip();
        if not q {
            return;
        }
        asking = True;
        error = "";
        res: str | None = None;
        res = await ask_notes(q);
        asking = False;
        if res is None {
            error = "Please type a question.";
            return;
        }
        answer = res;
    }

    <div>
        <h2>Ask AI about your notes</h2>
        <div className="card">
            <form onSubmit={ask}>
                <textarea placeholder="Ask a question about your notes..." value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
                <button className="primary" type="submit" disabled={asking}>
                    {"Thinking..." if asking else "Ask"}
                </button>
            </form>
            {error and <p className="error">{error}</p>}
            {answer and <div className="answer-box">{answer}</div>}
        </div>
    </div>
}
