import from store { ask_about_notes }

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
        result: str = "";
        result = await ask_about_notes(question);
        asking = False;
        answer = result;
    }

    <div>
        <h2>Ask AI about your notes</h2>
        <form onSubmit={submit} style={{display: "flex", flexDirection: "column", gap: "8px"}}>
            <textarea placeholder="Ask a question about your notes..." value={question} rows={3}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={asking}>{"Thinking..." if asking else "Ask"}</button>
        </form>
        {error and <p style={{color: "red"}}>{error}</p>}
        {answer and <div style={{marginTop: "16px", padding: "12px", border: "1px solid #ddd", borderRadius: "6px"}}>
            <strong>Answer:</strong>
            <p>{answer}</p>
        </div>}
    </div>
}
