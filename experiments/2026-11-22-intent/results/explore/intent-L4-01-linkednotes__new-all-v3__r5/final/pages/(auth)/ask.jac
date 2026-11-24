import from ai { ask_about_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        history: list[dict[str, str]] = [],
        asking: bool = False;

    async def submit(e: FormEvent) {
        e.preventDefault();
        q = question.strip();
        if not q { return; }
        asking = True;
        history = history + [{"role": "user", "text": q}];
        question = "";
        answer: str = "";
        answer = await ask_about_notes(q);
        history = history + [{"role": "ai", "text": answer}];
        asking = False;
    }

    <div className="ask-page">
        <h1>Ask AI about your notes</h1>
        <p className="muted">Ask a question and the AI will answer using everything you've written.</p>

        <div className="chat-log">
            {[
                <div key={str(idx)} className={"chat-msg chat-" + history[idx]["role"]}>
                    <span className="chat-role">{"You" if history[idx]["role"] == "user" else "AI"}</span>
                    <p>{history[idx]["text"]}</p>
                </div>
                for idx in range(len(history))
            ]}
            {asking and <div className="chat-msg chat-ai">
                <span className="chat-role">AI</span>
                <p className="muted">Thinking...</p>
            </div>}
        </div>

        <form onSubmit={submit}>
            <input placeholder="Ask something about your notes..." value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={asking}>Ask</button>
        </form>
    </div>
}
