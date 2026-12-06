import from "@jac/runtime" { ChangeEvent, FormEvent }
import from store { Summary, add_summary, list_summaries, delete_summary, Sentiment }

def:pub IndexPage -> JsxPage {
    has summaries: list[Summary] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";
        result: Summary | None = None;
        result = await add_summary(text);
        loading = False;
        if result is None {
            error = "Failed to summarize. Please try again.";
            return;
        }
        text = "";
        await load();
    }

    async def handle_delete(title: str) {
        await delete_summary(title);
        await load();
    }

    button_text: str = "Summarizing..." if loading else "Summarize";

    <div>
        <h1>Text Summarizer</h1>
        <p>Paste any text to get a summary with key points and sentiment analysis.</p>

        <form onSubmit={handle_submit}>
            <textarea placeholder="Paste your text here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit" disabled={loading}>
                {button_text}
            </button>
        </form>

        {error and <div>{error}</div>}

        {len(summaries) == 0 and not loading and <p>No summaries yet. Paste some text to get started.</p>}

        <div>
            {[
                <div key={s.title}>
                    <h3>{s.title}</h3>
                    <p>Sentiment: {s.sentiment}</p>
                    <div>
                        <p>Key Points:</p>
                        <ul>
                            {[<li key={point}>{point}</li> for point in s.points]}
                        </ul>
                    </div>
                    <details>
                        <summary>View original text</summary>
                        <p>{s.text}</p>
                    </details>
                    <button onClick={lambda { handle_delete(s.title); }}>Delete</button>
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}
