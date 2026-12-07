import from "@jac/runtime" { useLocation }
import from store { Summary, add_summary, list_summaries, delete_summary }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter text to summarize";
            return;
        }

        loading = True;
        error = "";

        result: Summary | None = None;
        result = await add_summary(text);

        if result is None {
            error = "Failed to summarize. Please try again.";
            loading = False;
            return;
        }

        text = "";
        await load();
        loading = False;
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok {
            await load();
        }
    }

    def sentiment_color(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "#28a745"; }
        if sentiment == "NEGATIVE" { return "#dc3545"; }
        return "#6c757d";
    }

    def sentiment_label(sentiment: str) -> str {
        if sentiment == "POSITIVE" { return "😊 Positive"; }
        if sentiment == "NEGATIVE" { return "😞 Negative"; }
        return "😐 Neutral";
    }


    <div>
        <h1>Briefly</h1>
        <p>Paste in long emails, articles, or notes to get a quick summary</p>

        <form onSubmit={submit}>
            <textarea
                placeholder="Paste your text here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button
                type="submit"
                disabled={loading}
            >
                {loading and "Summarizing..."}
                {not loading and "Summarize"}
            </button>
        </form>

        {error and <p>{error}</p>}

        {len(summaries) == 0 and <p>No summaries yet. Add one above!</p>}

        {len(summaries) > 0 and <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {[
                <div key={jid(s)}>
                    <div>
                        <h3>{s.title}</h3>
                        <button onClick={lambda { remove(jid(s)); }}>Delete</button>
                    </div>

                    <div>
                        <span>{sentiment_label(str(s.sentiment))}</span>
                    </div>

                    <div>
                        <p>Key Points:</p>
                        <ul>
                            {[
                                <li key={point}>{point}</li>
                                for point in s.keyPoints
                            ]}
                        </ul>
                    </div>

                    <details>
                        <summary>View original text</summary>
                        <p>{s.originalText}</p>
                    </details>
                </div>
                for s in summaries
            ]}
        </div>}
    </div>
}
