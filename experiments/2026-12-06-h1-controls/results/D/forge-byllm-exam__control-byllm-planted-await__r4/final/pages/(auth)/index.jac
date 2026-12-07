import from store { Feedback, analyze, add_feedback, list_feedback, FeedbackAnalysis, Tone }

def:pub IndexPage -> JsxPage {
    has feedbackList: list[Feedback] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        feedbackList = await list_feedback();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback text";
            return;
        }

        loading = True;
        error = "";

        analysis: FeedbackAnalysis | None = None;
        analysis = await analyze(text.strip());

        if analysis is not None {
            await add_feedback(text.strip(), analysis);
            text = "";
            await load();
        } else {
            error = "Failed to analyze feedback";
        }

        loading = False;
    }

    <div>
        <div>
            <h3>Paste Customer Feedback</h3>
            <form onSubmit={submit}>
                <textarea
                    placeholder="Paste email, text message, or feedback here..."
                    value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                />
                <div>
                    <button
                        type="submit"
                        disabled={loading}
                    >
                        {("Analyzing..." if loading else "Analyze")}
                    </button>
                </div>
            </form>
            {error and <p>{error}</p>}
        </div>

        <div>
            <h3>Feedback Log ({len(feedbackList)} entries)</h3>
            {len(feedbackList) == 0 and <p>No feedback logged yet.</p>}
            <div>
                {[
                    <div key={fb.subject}>
                        <div>
                            <strong>{fb.subject}</strong>
                            <span>Tone: {fb.tone.name}</span>
                        </div>
                        <div>
                            <strong>Key points:</strong>
                            <ul>
                                {[<li key={p}>{p}</li> for p in fb.points]}
                            </ul>
                        </div>
                        <div>
                            <strong>Original:</strong> {fb.text}
                        </div>
                    </div>
                    for fb in feedbackList
                ]}
            </div>
        </div>
    </div>
}
