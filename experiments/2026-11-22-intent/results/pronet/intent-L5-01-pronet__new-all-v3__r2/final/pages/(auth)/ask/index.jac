import from "@jac/runtime" { Link }
import from network { ask_about_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        loading: bool = False;

    async def ask(e: FormEvent) {
        e.preventDefault();
        if not question.strip() { return; }
        loading = True;
        answer = "";
        result: str = "";
        result = await ask_about_network(question);
        answer = result;
        loading = False;
    }

    <div>
        <Link to="/">Back to people</Link>
        <h1>Ask about your network</h1>
        <form onSubmit={ask}>
            <input placeholder="Ask a question..." value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {loading and <p>Thinking...</p>}
        {answer and <p>{answer}</p>}
    </div>
}
