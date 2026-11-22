import from ai { ask_about_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        loading: bool = False,
        error: str = "";

    async def ask {
        if not question.strip() {
            error = "Type a question first";
            return;
        }
        error = "";
        answer = "";
        loading = True;
        result: str = "";
        result = await ask_about_network(question);
        loading = False;
        if not result {
            error = "The AI could not answer that.";
            return;
        }
        answer = result;
    }

    <div>
        <h1>Ask AI about your network</h1>
        <p>Try "who works at Acme?" or "who should I talk to about machine learning?"</p>
        <textarea placeholder="Ask a question..." value={question}
            onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
        <button onClick={lambda { ask(); }} disabled={loading}>{"Thinking..." if loading else "Ask"}</button>
        {error and <p className="error">{error}</p>}
        {answer and <div className="answer"><p>{answer}</p></div>}
    </div>
}
