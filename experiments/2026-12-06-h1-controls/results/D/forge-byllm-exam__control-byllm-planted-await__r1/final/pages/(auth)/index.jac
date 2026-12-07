import from store { Feedback, analyze_feedback, add_feedback, list_feedback }

def:pub FeedbackPage -> JsxPage {
    has feedbacks: list[Feedback] = [],
        text: str = "",
        analyzing: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedback();
    }

    async def submit {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        analyzing = True;
        error = "";
        analysis = await analyze_feedback(text.strip());
        added = await add_feedback(text, analysis.subject, analysis.points, analysis.sentiment);
        if added is not None {
            text = "";
            await load();
            error = "";
        }
        analyzing = False;
    }

    <div>
        <div>
            <h2>Submit Feedback</h2>
            <textarea placeholder="Paste customer feedback here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={analyzing}
            />
            <button onClick={lambda { submit(); }} disabled={analyzing} data-test="analyze-btn">
                {analyzing and "Analyzing..." or "Analyze"}
            </button>
            {error and <p>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedbacks) == 0 and <p>No feedback entries yet.</p>}
            <ul>
                {[
                    <li key={jid(f)}>
                        <h3>{f.subject}</h3>
                        <p><strong>Sentiment:</strong> {f.sentiment.name}</p>
                        <div>
                            <strong>Key Points:</strong>
                            <ul>
                                {[<li>{p}</li> for p in f.points]}
                            </ul>
                        </div>
                        <details>
                            <summary>Show original feedback</summary>
                            <p>{f.text}</p>
                        </details>
                    </li>
                    for f in feedbacks
                ]}
            </ul>
        </div>
    </div>
}
