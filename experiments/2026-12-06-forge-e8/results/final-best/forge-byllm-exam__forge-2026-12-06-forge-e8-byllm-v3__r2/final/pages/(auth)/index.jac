import from store { Feedback, add_feedback, ListFeedback }

def:pub HomePage -> JsxPage {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        new_feedback: Feedback | None = None;
        new_feedback = await add_feedback(text);
        if new_feedback is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }
        text = "";
        await load();
        loading = False;
    }

    <div class="home-page">
        <div class="form-section">
            <h2>Add Feedback</h2>
            <form onSubmit={submit}>
                <textarea placeholder="Paste customer feedback here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    rows={5}
                    disabled={loading}/>
                <button type="submit" disabled={loading}>
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </form>
            {error and <p class="error">{error}</p>}
        </div>

        <div class="log-section">
            <h2>Feedback Log</h2>
            {len(feedback_list) == 0 and
                <p class="empty">No feedback entries yet.</p>
            }
            {len(feedback_list) > 0 and
                <div class="feedback-list">
                    {[
                        <div key={jid(f)} class="feedback-entry">
                            <div class="entry-header">
                                <h3>{f.subject}</h3>
                                <span class={"tone tone-" + f.tone}>{f.tone}</span>
                            </div>
                            <ul class="bullets">
                                {[
                                    <li key={j}>{f.bullets[j]}</li>
                                    for j in range(0, len(f.bullets))
                                ]}
                            </ul>
                        </div>
                        for f in feedback_list
                    ]}
                </div>
            }
        </div>
    </div>
}
