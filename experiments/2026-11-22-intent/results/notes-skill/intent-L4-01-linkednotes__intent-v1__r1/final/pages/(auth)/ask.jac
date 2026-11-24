import from ai { ask_about_notes }

def:pub AskPage -> JsxPage {
    has question: str = "",
        asking: bool = False,
        history: list[dict[str, str]] = [];

    async def ask(e: FormEvent) {
        e.preventDefault();
        q = question.strip();
        if not q {
            return;
        }
        asking = True;
        a = await ask_about_notes(q);
        history = history + [{"id": str(len(history)), "question": q, "answer": a}];
        question = "";
        asking = False;
    }

    <div>
        <h1>Ask about your notes</h1>
        <p>Ask a question and the AI will answer using everything you've written.</p>
        <form onSubmit={ask} style={{"display": "flex", "gap": "8px", "marginBottom": "24px"}}>
            <input placeholder="What did I write about...?" style={{"flex": "1"}} value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit" disabled={asking}>{"Asking..." if asking else "Ask"}</button>
        </form>
        <ul style={{"listStyle": "none", "padding": 0, "display": "flex", "flexDirection": "column", "gap": "16px"}}>
            {[
                <li key={item["id"]} style={{"padding": "12px", "border": "1px solid #eee", "borderRadius": "6px"}}>
                    <p style={{"fontWeight": "bold", "margin": "0 0 8px 0"}}>{item["question"]}</p>
                    <p style={{"margin": 0, "whiteSpace": "pre-wrap"}}>{item["answer"]}</p>
                </li>
                for item in history
            ]}
        </ul>
    </div>
}
