import from store { Feedback, analyze, add_feedback, ListFeedback, Sentiment }

def:pub Home -> JsxPage {
    has text: str = "",
        feedbackList: list[Feedback] = [],
        loading: bool = False,
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        res = root spawn ListFeedback();
        feedbackList = list(reversed(res.reports));
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        analysis = await analyze(text.strip());
        await add_feedback(text.strip(), analysis);
        text = "";
        await load();
        loading = False;
    }

    <div style={{ maxWidth: '900px', margin: '0 auto', padding: '2rem' }}>
        <form onSubmit={submit} style={{ backgroundColor: 'white', padding: '2rem', borderRadius: '8px', marginBottom: '2rem', boxShadow: '0 1px 3px rgba(0,0,0,0.1)' }}>
            <h2 style={{ marginTop: 0, marginBottom: '1rem' }}>Enter Customer Feedback</h2>
            <textarea
                placeholder="Paste customer feedback here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{ width: '100%', minHeight: '120px', padding: '0.75rem', border: '1px solid #ccc', borderRadius: '4px', fontFamily: 'monospace', boxSizing: 'border-box', fontSize: '0.95rem' }}
            />
            {error and <p style={{ color: '#dc2626', margin: '0.5rem 0 0 0' }}>{error}</p>}
            {loading and <button disabled={True} style={{ marginTop: '1rem', padding: '0.75rem 1.5rem', backgroundColor: '#9ca3af', color: 'white', border: 'none', borderRadius: '4px', cursor: 'not-allowed', fontWeight: 'bold' }}>
                Analyzing...
            </button>}
            {not loading and <button type="submit" style={{ marginTop: '1rem', padding: '0.75rem 1.5rem', backgroundColor: '#2563eb', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontWeight: 'bold' }}>
                Analyze Feedback
            </button>}
        </form>

        <div style={{ backgroundColor: 'white', borderRadius: '8px', boxShadow: '0 1px 3px rgba(0,0,0,0.1)', overflow: 'hidden' }}>
            <div style={{ padding: '1.5rem', borderBottom: '1px solid #e5e7eb', backgroundColor: '#f9fafb' }}>
                <h2 style={{ margin: 0 }}>Feedback Log ({len(feedbackList)} entries)</h2>
            </div>
            {len(feedbackList) == 0 and <div style={{ padding: '2rem', textAlign: 'center', color: '#6b7280' }}>
                No feedback entries yet. Start by pasting some customer feedback above.
            </div>}
            {len(feedbackList) > 0 and <div>
                {[
                    <FeedbackItem key={jid(f)} feedback={f} />
                    for f in feedbackList
                ]}
            </div>}
        </div>
    </div>
}

def:pub FeedbackItem(feedback: Feedback) -> JsxElement {
    sentimentBg = "";
    sentimentLabel = "";
    if feedback.sentiment.name == "POSITIVE" {
        sentimentBg = "#16a34a";
        sentimentLabel = "😊 Positive";
    } elif feedback.sentiment.name == "NEGATIVE" {
        sentimentBg = "#dc2626";
        sentimentLabel = "😞 Negative";
    } else {
        sentimentBg = "#6b7280";
        sentimentLabel = "😐 Neutral";
    }

    <div style={{ padding: '1.5rem', borderBottom: '1px solid #e5e7eb' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '0.75rem' }}>
            <h3 style={{ margin: '0 0 0.5rem 0', fontSize: '1.1rem', flex: 1 }}>
                {feedback.subject}
            </h3>
            <span style={{ backgroundColor: sentimentBg, color: 'white', padding: '0.25rem 0.75rem', borderRadius: '12px', fontSize: '0.85rem', fontWeight: 'bold', whiteSpace: 'nowrap', marginLeft: '1rem' }}>
                {sentimentLabel}
            </span>
        </div>
        <p style={{ margin: '0 0 0.75rem 0', color: '#6b7280', fontSize: '0.9rem' }}>
            {feedback.text}
        </p>
        <div style={{ marginTop: '0.75rem' }}>
            <p style={{ margin: '0 0 0.5rem 0', fontWeight: 'bold', fontSize: '0.9rem', color: '#374151' }}>
                Key points:
            </p>
            <ul style={{ margin: '0.5rem 0 0 1.5rem', paddingLeft: 0 }}>
                {[
                    <li key={point} style={{ marginBottom: '0.25rem', color: '#4b5563' }}>
                        {point}
                    </li>
                    for point in feedback.points
                ]}
            </ul>
        </div>
    </div>
}
