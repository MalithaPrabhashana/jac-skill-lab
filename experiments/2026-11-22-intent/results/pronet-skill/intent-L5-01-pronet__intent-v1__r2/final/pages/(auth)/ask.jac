import from store { ask_about_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        loading: bool = False;

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not question.strip() { return; }
        loading = True;
        answer = "";
        answer = await ask_about_network(question);
        loading = False;
    }

    <div>
        <h2>Ask about your network</h2>
        <form onSubmit={submit} style={{"display": "flex", "flexDirection": "column", "gap": "8px", "maxWidth": "480px"}}>
            <textarea placeholder="e.g. Who on my network knows Python?" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={loading}>{"Thinking..." if loading else "Ask"}</button>
        </form>

        {answer and <div style={{"border": "1px solid #ddd", "borderRadius": "6px", "padding": "12px", "marginTop": "16px"}}>
            <p>{answer}</p>
        </div>}
    </div>
}
