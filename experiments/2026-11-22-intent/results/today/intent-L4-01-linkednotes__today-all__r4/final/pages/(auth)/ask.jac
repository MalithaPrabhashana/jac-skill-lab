import from ai { ask_about_notes }

def:pub AskPage -> JsxPage {
    has question: str = "", asking: bool = False, history: list[dict[str, str]] = [];

    async def handleAsk {
        q = question.strip();
        if len(q) == 0 {
            return;
        }
        asking = True;
        a = await ask_about_notes(q);
        asking = False;
        history = history + [{"question": q, "answer": a}];
        question = "";
    }

    <div className="stack">
        <h1 className="page-title">Ask about your notes</h1>
        <p className="muted small">Ask a question in plain language. The AI answers using the content of your notes.</p>
        <div className="row">
            <input className="input" placeholder="Ask a question about your notes..." value={question}
                   onChange={lambda (e: ChangeEvent) { question = e.target.value; }} />
            <button className="btn btn-primary" disabled={asking} onClick={handleAsk}>
                {"Thinking..." if asking else "Ask"}
            </button>
        </div>
        {if len(history) > 0 {
            <ul className="plain">
                {for (idx, item) in enumerate(history) {
                    <li key={idx} className="card chat-item">
                        <p className="chat-question">{item["question"]}</p>
                        <p className="chat-answer muted">{item["answer"]}</p>
                    </li>
                }}
            </ul>
        }}
    </div>
}
