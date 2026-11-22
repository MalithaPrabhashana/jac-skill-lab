import from store { ask_about_notes }

glob cardStyle: dict[str, object] = {
    "background": "#fff", "padding": "20px", "borderRadius": "10px",
    "boxShadow": "0 1px 3px rgba(0,0,0,0.06)"
};
glob inputStyle: dict[str, object] = {
    "display": "block", "width": "100%", "padding": "10px",
    "marginBottom": "10px", "border": "1px solid #d1d5db",
    "borderRadius": "6px", "boxSizing": "border-box", "fontFamily": "inherit"
};
glob btnStyle: dict[str, object] = {
    "padding": "9px 16px", "background": "#2563eb", "color": "#fff",
    "border": "none", "borderRadius": "6px", "cursor": "pointer"
};
glob mutedStyle: dict[str, object] = {"color": "#6b7280"};
glob answerBoxStyle: dict[str, object] = {
    "background": "#eff6ff", "padding": "16px", "borderRadius": "8px",
    "marginTop": "16px", "color": "#1e3a8a"
};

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
        res: str = "";
        res = await ask_about_notes(question);
        asking = False;
        answer = res;
    }

    <div style={cardStyle}>
        <h2 style={ {"marginTop": "0"} }>Ask AI about your notes</h2>
        <p style={mutedStyle}>Ask a question and the AI will look across all of your notes for an answer.</p>
        <form onSubmit={ask}>
            <textarea
                style={inputStyle}
                placeholder="e.g. What did I decide about the launch date?"
                value={question}
                rows={3}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button style={btnStyle} type="submit" disabled={asking}>
                {"Thinking..." if asking else "Ask"}
            </button>
        </form>
        {answer and <div style={answerBoxStyle}>
            <h3 style={ {"marginTop": "0"} }>Answer</h3>
            <p style={ {"margin": "0"} }>{answer}</p>
        </div>}
    </div>
}
