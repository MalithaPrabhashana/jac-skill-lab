import from server.ai { ask_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        busy: bool = False;

    async def submit (e: FormEvent) {
        e.preventDefault();
        if not question.strip() or busy { return; }
        busy = True;
        answer = "";
        answer = await ask_notes(question);
        busy = False;
    }

    <div>
        <h1>Ask AI about your notes</h1>
        <form onSubmit={submit} style={{display: "flex", gap: "8px", marginBottom: "16px"}}>
            <input placeholder="Ask a question about your notes..." value={question}
                style={{flex: 1}}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={busy}>{"Asking..." if busy else "Ask"}</button>
        </form>
        {answer and <div style={{border: "1px solid #ddd", borderRadius: "6px", padding: "12px", whiteSpace: "pre-wrap"}}>{answer}</div>}
    </div>
}
