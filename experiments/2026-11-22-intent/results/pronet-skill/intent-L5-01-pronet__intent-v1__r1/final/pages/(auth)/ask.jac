import from ai { ask_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False;

    async def submitQuestion(e: FormEvent) {
        e.preventDefault();
        if not question.strip() {
            return;
        }
        asking = True;
        answer = "";
        result: str = "";
        result = await ask_network(question);
        asking = False;
        answer = result;
    }

    <div>
        <h1>Ask about your network</h1>
        <form onSubmit={submitQuestion}>
            <input placeholder="Ask a question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {asking and <p>Thinking...</p>}
        {answer and <div>
            <h2>Answer</h2>
            <p>{answer}</p>
        </div>}
    </div>
}
