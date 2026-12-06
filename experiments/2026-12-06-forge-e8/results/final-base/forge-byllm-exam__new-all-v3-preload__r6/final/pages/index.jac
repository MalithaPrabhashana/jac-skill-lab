import from "@jac/runtime" { useNavigate }
import from store { Feedback, Sentiment, add_feedback, list_feedback, delete_feedback }

def:pub Home -> JsxPage {
    has feedbacks: list[Feedback] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        feedbacks = await list_feedback();
    }

    async def analyze {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        if result is None {
            error = "Failed to analyze feedback";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_feedback(id);
        if ok { await load(); }
    }

    def sentiment_color(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "#4caf50"; }
        if s == Sentiment.NEGATIVE { return "#f44336"; }
        return "#ff9800";
    }

    def sentiment_label(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "Positive"; }
        if s == Sentiment.NEGATIVE { return "Negative"; }
        return "Neutral";
    }

    css: str = "body { font-family: system-ui, sans-serif; margin: 0; } .container { max-width: 900px; margin: 0 auto; padding: 2rem 1rem; } h1 { text-align: center; color: #333; } .analyzer { background: white; padding: 2rem; border-radius: 8px; border: 1px solid #ddd; margin-bottom: 2rem; } .analyzer h2 { margin-top: 0; } textarea { width: 100%; min-height: 120px; padding: 1rem; border: 1px solid #ddd; border-radius: 4px; font-family: inherit; font-size: 1rem; box-sizing: border-box; } .button-group { margin-top: 1rem; display: flex; gap: 1rem; } .button-group button { padding: 0.75rem 1.5rem; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; } .btn-analyze { background: #0066cc; color: white; } .btn-analyze:hover:not(:disabled) { background: #0052a3; } .btn-analyze:disabled { background: #ccc; cursor: not-allowed; } .error { color: #d32f2f; margin-top: 1rem; padding: 0.75rem; background: #ffebee; border-radius: 4px; } .loading { text-align: center; color: #666; margin: 1rem 0; } .feedback-list { margin-top: 2rem; } .feedback-item { background: white; padding: 1.5rem; border-radius: 8px; border-left: 4px solid #ddd; margin-bottom: 1rem; } .feedback-header { display: flex; justify-content: space-between; align-items: start; gap: 1rem; } .feedback-subject { font-weight: bold; font-size: 1.1rem; margin-bottom: 0.5rem; } .sentiment-badge { display: inline-block; padding: 0.25rem 0.75rem; border-radius: 20px; color: white; font-size: 0.85rem; font-weight: bold; margin-bottom: 0.5rem; } .feedback-points { margin: 1rem 0; } .feedback-points ul { margin: 0.5rem 0; padding-left: 1.5rem; } .feedback-points li { margin-bottom: 0.5rem; } .feedback-text { margin: 1rem 0; padding: 0.75rem; background: #f5f5f5; border-radius: 4px; font-size: 0.9rem; color: #666; } .btn-delete { background: #f44336; color: white; padding: 0.5rem 1rem; border: none; border-radius: 4px; cursor: pointer; font-size: 0.9rem; min-width: 80px; } .btn-delete:hover { background: #da190b; } .empty { text-align: center; color: #999; padding: 2rem; }";

    <div class="container">
        <style>{css}</style>
        <h1>Bakery Feedback Analyzer</h1>
        
        <div class="analyzer">
            <h2>Analyze Customer Feedback</h2>
            <textarea 
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste customer feedback (email, text, etc.)"
                disabled={loading}
            />
            <div class="button-group">
                <button 
                    class="btn-analyze" 
                    onClick={lambda { analyze(); }}
                    disabled={loading or not text.strip()}
                >
                    {loading and "Analyzing..." or "Analyze"}
                </button>
            </div>
            {error and <div class="error">{error}</div>}
            {loading and <div class="loading">Processing feedback with AI...</div>}
        </div>

        <h2>Feedback Log</h2>
        {len(feedbacks) == 0 and <div class="empty">No feedback logged yet. Enter some to get started!</div>}
        {len(feedbacks) > 0 and <div class="feedback-list">
            {[
                <div key={jid(f)} class="feedback-item">
                    <div class="feedback-header">
                        <div style={{"flex": "1"}}>
                            <div class="feedback-subject">{f.analysis.subject}</div>
                            <div>
                                <span class="sentiment-badge" style={{"background": sentiment_color(f.analysis.sentiment)}}>
                                    {sentiment_label(f.analysis.sentiment)}
                                </span>
                            </div>
                            <div class="feedback-points">
                                <strong>Key Points:</strong>
                                <ul>
                                    {[<li key={p}>{p}</li> for p in f.analysis.points]}
                                </ul>
                            </div>
                            <div class="feedback-text">
                                <strong>Original:</strong> {f.text}
                            </div>
                        </div>
                        <button class="btn-delete" onClick={lambda { remove(jid(f)); }}>Delete</button>
                    </div>
                </div>
                for f in feedbacks
            ]}
        </div>}
    </div>
}
