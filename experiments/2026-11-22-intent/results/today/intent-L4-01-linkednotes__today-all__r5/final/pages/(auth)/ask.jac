import from ...ai { ask_about_notes }
import from ...components.NavBar { NavBar }

def:pub AskPage -> JsxPage {
    has question: str = "",
        history: list[dict[str, str]] = [],
        asking: bool = False,
        error: str = "";

    async def handleAsk(e: FormEvent) -> None {
        e.preventDefault();
        q = question.strip();
        if not q {
            return;
        }
        asking = True;
        error = "";
        result = "";
        try {
            result = await ask_about_notes(q);
        } except Exception {
            error = "Could not get an answer right now.";
            asking = False;
            return;
        }
        asking = False;
        history = [{"question": q, "answer": result}] + history;
        question = "";
    }

    <div>
        <NavBar />
        <main className="container stack">
            <h1 className="title">Ask AI about your notes</h1>
            {if error { <p className="text-error">{error}</p> }}
            <form className="row" onSubmit={handleAsk}>
                <input
                    className="field"
                    placeholder="Ask a question about your notes..."
                    value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                />
                <button type="submit" disabled={asking} className="btn">
                    {"Thinking..." if asking else "Ask"}
                </button>
            </form>
            <div className="stack-sm">
                {for (i, turn) in enumerate(history) {
                    <div key={i} className="ask-turn">
                        <p className="q">{turn["question"]}</p>
                        <p className="a">{turn["answer"]}</p>
                    </div>
                }}
            </div>
        </main>
    </div>
}
