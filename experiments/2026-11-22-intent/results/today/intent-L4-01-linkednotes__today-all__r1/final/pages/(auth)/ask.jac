import from notes.ai { ask_about_notes }
import from components.NavBar { NavBar }

def:pub AskPage() -> JsxPage {
    has question: str = "",
        answer: str = "",
        asking: bool = False;

    async def handleAsk(e: any) -> None {
        e.preventDefault();
        clean = question.strip();
        if not clean {
            return;
        }
        asking = True;
        answer = "";
        answer = await ask_about_notes(clean);
        asking = False;
    }

    <div>
        <NavBar />
        <div className="page">
            <h1>Ask AI about your notes</h1>
            <p className="muted">
                Ask a question and the assistant will look through everything you've written.
            </p>

            <form onSubmit={handleAsk} className="note-editor">
                <textarea
                    value={question}
                    onChange={lambda (e: any) { question = e.target.value; }}
                    placeholder="e.g. What did I write about the Q3 roadmap?"
                    style={{"minHeight": "90px"}}
                />
                <div className="row">
                    <button type="submit" className="btn-primary" disabled={asking}>
                        {"Thinking..." if asking else "Ask"}
                    </button>
                </div>
            </form>

            {if answer {
                <div className="ask-answer">{answer}</div>
            }}
        </div>
    </div>
}
