import from models { ask_network }

obj ChatTurn {
    has turnId: int,
        question: str,
        answer: str;
}

def:pub AskPage -> JsxPage {
    has question: str = "",
        history: list[ChatTurn] = [],
        asking: bool = False,
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        q: str = question.strip();
        if not q {
            return;
        }
        asking = True;
        error = "";
        question = "";
        answer: str = "";
        answer = await ask_network(q);
        if not answer {
            error = "The AI could not answer that. Try again.";
        } else {
            history = history + [ChatTurn(turnId=len(history), question=q, answer=answer)];
        }
        asking = False;
    }

    <div>
        <div className="card">
            <h2>Ask AI about your network</h2>
            <p className="muted">Ask about people, their skills, connections, or job openings.</p>
            <form onSubmit={submit}>
                <input placeholder="Who on my network knows Python?" value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
                {error and <p className="error">{error}</p>}
                <button type="submit" className="btn" disabled={asking}>
                    {"Thinking..." if asking else "Ask"}
                </button>
            </form>
        </div>
        {[
            <div className="card" key={str(turn.turnId)}>
                <p className="person-name">You asked: {turn.question}</p>
                <p className="post-text">{turn.answer}</p>
            </div>
            for turn in list(reversed(history))
        ]}
    </div>
}
