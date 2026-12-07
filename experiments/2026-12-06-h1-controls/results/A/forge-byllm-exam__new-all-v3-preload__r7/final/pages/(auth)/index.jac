import from "@jac/runtime" { useLocation }
import from store { Feedback, add_feedback, list_feedback, remove_feedback }

def:pub FeedbackPage -> JsxPage {
    has items: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        items = await list_feedback();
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
        new_feedback = await add_feedback(text.strip());
        loading = False;
        if new_feedback is None {
            error = "Failed to add feedback";
            return;
        }
        text = "";
        await load();
    }

    async def delete(id: str) {
        ok: bool = False;
        ok = await remove_feedback(id);
        if ok {
            await load();
        }
    }

    button_text: str = "";
    if loading { button_text = "Analyzing..."; }
    else { button_text = "Analyze Feedback"; }

    <div>
        <h1>Customer Feedback Log</h1>
        
        <div>
            <h2>Add New Feedback</h2>
            <form onSubmit={submit}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste customer feedback here..."/>
                <button type="submit" disabled={loading}>
                    {button_text}
                </button>
            </form>
            {error and <p>{error}</p>}
        </div>

        <div>
            <h2>Feedback History ({len(items)} entries)</h2>
            {len(items) > 0 and <div>
                {[
                    <div key={jid(f)}>
                        <h3>{f.subject}</h3>
                        <p>Sentiment: {f.sentiment}</p>
                        <ul>
                            {[
                                <li>{p}</li>
                                for p in f.points
                            ]}
                        </ul>
                        <button onClick={lambda { delete(jid(f)); }}>Delete</button>
                        <details>
                            <summary>Details</summary>
                            <p>{f.text}</p>
                        </details>
                    </div>
                    for f in items
                ]}
            </div>}
            {len(items) == 0 and <p>No feedback yet. Add some to get started!</p>}
        </div>
    </div>
}
