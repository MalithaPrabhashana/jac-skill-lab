import from ai { ask_about_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False;

    async def ask(e: FormEvent) {
        e.preventDefault();
        if not question.strip() {
            return;
        }
        asking = True;
        answer = "";
        result: str = "";
        result = await ask_about_notes(question);
        answer = result;
        asking = False;
    }

    <div>
        <h2>Ask about your notes</h2>
        <p>Ask a question and the AI will answer using the content of all your notes.</p>
        <form onSubmit={ask}>
            <input placeholder="Ask a question..." value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={asking}>{"Asking..." if asking else "Ask"}</button>
        </form>
        {answer and <div>
            <h3>Answer</h3>
            <p>{answer}</p>
        </div>}
    </div>
}
