import from store { add_feedback, list_feedback, Feedback }

def:pub HomePage -> JsxPage {
    has feedback: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback = await list_feedback();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        if made is None {
            error = "Could not analyze feedback";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    <div>
        <style>{"form { margin-bottom: 2rem; } textarea { width: 100%; min-height: 100px; padding: 0.5rem; font-family: system-ui; box-sizing: border-box; } button { background: #333; color: white; padding: 0.5rem 1rem; border: none; cursor: pointer; margin-top: 0.5rem; } button:hover { background: #555; } button:disabled { background: #999; cursor: not-allowed; } .error { color: #c33; margin: 0.5rem 0; } .log { margin-top: 2rem; } .feedback-item { border-left: 4px solid #ddd; padding: 1rem; margin: 1rem 0; } .feedback-item.positive { border-left-color: #3c3; } .feedback-item.negative { border-left-color: #c33; } .feedback-item.neutral { border-left-color: #69c; } .feedback-item h3 { margin: 0 0 0.5rem 0; } .tone { font-weight: bold; margin: 0.5rem 0; } .points { margin-left: 1.5rem; }"}</style>

        <h1>Feedback Analysis</h1>
        <form onSubmit={submit}>
            <textarea placeholder="Paste customer feedback here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit" disabled={loading}>{loading and "Analyzing..." or "Analyze"}</button>
        </form>
        {error and <p class="error">{error}</p>}

        <div class="log">
            <h2>Feedback Log ({len(feedback)})</h2>
            {len(feedback) == 0 and <p>No feedback yet. Start by pasting customer messages above.</p>}
            <ul>
                {[
                    <li key={jid(f)}>
                        <div class={f"feedback-item {f.tone}"}>
                            <h3>{f.title}</h3>
                            <div class="tone">Tone: <strong>{f.tone}</strong></div>
                            <div class="points">
                                <strong>Key points:</strong>
                                <ul>
                                    {[<li>{point}</li> for point in f.points]}
                                </ul>
                            </div>
                        </div>
                    </li>
                    for f in feedback
                ]}
            </ul>
        </div>
    </div>
}
