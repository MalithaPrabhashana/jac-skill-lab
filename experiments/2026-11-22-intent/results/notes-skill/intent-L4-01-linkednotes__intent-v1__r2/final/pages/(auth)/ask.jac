import from ai { ask_about_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False;

    async def ask {
        if not question.strip() {
            return;
        }
        asking = True;
        answer = await ask_about_notes(question);
        asking = False;
    }

    <div>
        <h1>Ask about your notes</h1>
        <p>Ask a question and the AI will answer using everything written across your notes.</p>
        <div style={{display: "flex", flexDirection: "column", gap: "8px"}}>
            <textarea placeholder="e.g. What did I decide about the launch date?" value={question} rows={3}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button onClick={lambda { ask(); }} disabled={asking} style={{alignSelf: "flex-start"}}>
                {"Thinking..." if asking else "Ask"}
            </button>
        </div>
        {answer and <p style={{background: "#f3f3f3", padding: "10px", borderRadius: "6px", marginTop: "16px"}}>{answer}</p>}
    </div>
}
