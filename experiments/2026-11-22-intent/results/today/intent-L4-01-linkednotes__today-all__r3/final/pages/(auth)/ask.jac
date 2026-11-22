import from ai { NotesAnswer, ask_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: NotesAnswer | None = None,
        asking: bool = False,
        error: str = "";

    async def handleAsk -> None {
        if not question.strip() {
            return;
        }
        asking = True;
        error = "";
        answer = None;
        try {
            answer = await ask_notes(question);
        } except Exception {
            error = "Could not get an answer right now.";
        }
        asking = False;
    }

    <div className="page">
        <h1>Ask about your notes</h1>
        <p className="empty-state">
            Ask a question and the AI will answer using the content of your notes.
        </p>
        <div className="new-note-card">
            <textarea
                placeholder="e.g. What did I decide about the launch date?"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button onClick={handleAsk} disabled={asking or not question.strip()}>
                {"Thinking..." if asking else "Ask"}
            </button>
        </div>

        {if error {
            <p className="error-text">{error}</p>
        }}

        {if answer is not None {
            <div className="ask-answer">
                <p>{answer.answer}</p>
                {if len(answer.referenced_titles) > 0 {
                    <div className="refs">
                        Based on: {", ".join(answer.referenced_titles)}
                    </div>
                }}
            </div>
        }}
    </div>
}
