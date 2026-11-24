import from server.ai { ask_about_my_network }

def:pub AskPage -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False,
        history: list[dict[str, str]] = [];

    async def submit(e: FormEvent) {
        e.preventDefault();
        if question.strip() == "" {
            return;
        }
        asked = question.strip();
        asking = True;
        answer = "";
        result: str = "";
        result = await ask_about_my_network(asked);
        history.append({"q": asked, "a": result});
        question = "";
        asking = False;
    }

    <div style={{"maxWidth": "640px"}}>
        <h1>Ask AI about your network</h1>
        <p style={{"color": "#666"}}>Ask about your connections, their skills, companies or recent posts.</p>
        <form onSubmit={submit} style={{"marginBottom": "20px"}}>
            <input placeholder="e.g. Who in my network works in design?" value={question}
                style={{"width": "100%", "padding": "10px", "marginBottom": "8px"}}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" style={{"padding": "8px 16px"}} disabled={asking}>
                {"Thinking..." if asking else "Ask"}
            </button>
        </form>
        <div style={{"display": "grid", "gap": "14px"}}>
            {[
                <div key={h["q"]} style={{"border": "1px solid #ddd", "borderRadius": "10px", "padding": "14px"}}>
                    <div style={{"fontWeight": "bold", "marginBottom": "6px"}}>{h["q"]}</div>
                    <div>{h["a"]}</div>
                </div>
                for h in reversed(history)
            ]}
        </div>
    </div>
}
