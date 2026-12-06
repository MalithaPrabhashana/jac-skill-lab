import from "@jac/runtime" { useNavigate }
import from store { Feedback, add_feedback, ListFeedback, delete_feedback, Sentiment }

def:pub FeedbackPage -> JsxPage {
    has text: str = "",
        error: str = "",
        loading: bool = False,
        feedback_list: list[Feedback] = [];

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if loading { return; }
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

    def sentiment_text(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "positive"; }
        if s == Sentiment.NEGATIVE { return "negative"; }
        return "neutral";
    }

    def sentiment_style(s: Sentiment) -> dict[str, object] {
        if s == Sentiment.POSITIVE { return {"color": "#0d7d3d"}; }
        if s == Sentiment.NEGATIVE { return {"color": "#cc0000"}; }
        return {"color": "#666"};
    }

    containerStyle: dict[str, object] = {"maxWidth": "1000px", "margin": "0 auto", "padding": "1rem"};
    sectionStyle: dict[str, object] = {"marginBottom": "2rem"};
    textareaStyle: dict[str, object] = {"width": "100%", "height": "120px", "padding": "0.5rem", "fontFamily": "inherit", "fontSize": "1rem", "boxSizing": "border-box"};
    buttonStyle: dict[str, object] = {"marginTop": "0.5rem", "padding": "0.5rem 1rem"};
    errorStyle: dict[str, object] = {"color": "#cc0000", "marginTop": "0.5rem"};
    emptyStyle: dict[str, object] = {"color": "#666"};
    cardStyle: dict[str, object] = {"border": "1px solid #ddd", "padding": "1rem", "marginBottom": "1rem", "borderRadius": "4px"};
    cardHeaderStyle: dict[str, object] = {"display": "flex", "justifyContent": "space-between", "alignItems": "start"};
    cardContentStyle: dict[str, object] = {"flex": "1"};
    titleStyle: dict[str, object] = {"margin": "0 0 0.5rem 0"};
    sentimentLabelStyle: dict[str, object] = {"color": "#666", "margin": "0 0 0.5rem 0", "fontSize": "0.9rem"};
    pointsStyle: dict[str, object] = {"marginBottom": "0.5rem"};
    pointsListStyle: dict[str, object] = {"margin": "0.5rem 0 0 0", "paddingLeft": "1.5rem"};
    textStyle: dict[str, object] = {"color": "#999", "fontSize": "0.85rem", "margin": "0.5rem 0 0 0", "padding": "0.5rem", "background": "#f5f5f5", "borderRadius": "2px", "maxHeight": "60px", "overflow": "auto"};
    deleteButtonStyle: dict[str, object] = {"marginLeft": "1rem", "padding": "0.4rem 0.8rem", "background": "#f0f0f0", "border": "1px solid #ccc", "cursor": "pointer", "borderRadius": "2px"};

    <div style={containerStyle}>
        <div style={sectionStyle}>
            <h2>Add Feedback</h2>
            <form onSubmit={submit}>
                <textarea value={text}
                    placeholder="Paste customer feedback here..."
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={textareaStyle}/>
                <button type="submit" disabled={loading or not text.strip()}
                    style={buttonStyle}>
                    {loading and "Analyzing..."}
                    {not loading and "Analyze"}
                </button>
            </form>
            {error and <p style={errorStyle}>{error}</p>}
        </div>

        <div>
            <h2>Feedback Log</h2>
            {len(feedback_list) == 0 and <p style={emptyStyle}>No feedback yet.</p>}
            {len(feedback_list) > 0 and <div>
                {[
                    <div key={jid(f)} style={cardStyle}>
                        <div style={cardHeaderStyle}>
                            <div style={cardContentStyle}>
                                <h3 style={titleStyle}>{f.subject}</h3>
                                <p style={sentimentLabelStyle}>
                                    Sentiment: <strong style={sentiment_style(f.sentiment)}>{sentiment_text(f.sentiment)}</strong>
                                </p>
                                <div style={pointsStyle}>
                                    <strong>Points:</strong>
                                    <ul style={pointsListStyle}>
                                        {[
                                            <li>{point}</li>
                                            for point in f.points
                                        ]}
                                    </ul>
                                </div>
                                <p style={textStyle}>
                                    <em>{f.text}</em>
                                </p>
                            </div>
                            <button onClick={lambda { remove(jid(f)); }}
                                style={deleteButtonStyle}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for f in feedback_list
                ]}
            </div>}
        </div>
    </div>
}
