import from server.ai { ask_about_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False,
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not question.strip() {
            return;
        }
        asking = True;
        error = "";
        answer = "";
        result: str = "";
        result = await ask_about_network(user_question=question);
        answer = result;
        asking = False;
    }

    <div>
        <h1>Ask about your network</h1>
        <form onSubmit={submit} className="card">
            <textarea placeholder="e.g. Who in my network knows Python?" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={asking}>{"Asking..." if asking else "Ask"}</button>
        </form>
        {error and <p className="error">{error}</p>}
        {answer and <div className="answer card"><p>{answer}</p></div>}
    </div>
}
