import from store { Message, add_message, ListMessages, Sentiment }

def:pub Home -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has loading: bool = False;
    has error: str = "";
    has analysis: Message | None = None;

    can with entry { load(); }

    async def load {
        res: any = None;
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def submit {
        if not text.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Failed to analyze message";
            loading = False;
            return;
        }
        analysis = made;
        text = "";
        loading = False;
        await load();
    }

    get_sentiment_class = lambda (s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "sentiment positive"; }
        if s == Sentiment.NEGATIVE { return "sentiment negative"; }
        return "sentiment neutral";
    };

    get_sentiment_text = lambda (s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "POSITIVE"; }
        if s == Sentiment.NEGATIVE { return "NEGATIVE"; }
        return "NEUTRAL";
    };

    <div class="home-container">
        <div class="form-section">
            <h2>Analyze Guest Message</h2>
            <textarea
                class="message-input"
                placeholder="Paste guest message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                disabled={loading}
            />
            <button class="submit-btn" onClick={lambda { submit(); }} disabled={loading} type="button">
                {loading and "Analyzing..." or "Analyze"}
            </button>
            {error and <p class="error">{error}</p>}
        </div>

        {analysis and <div class="analysis-result">
            <h3>{analysis.title}</h3>
            <div class={get_sentiment_class(analysis.sentiment)}>
                <strong>Sentiment:</strong> {get_sentiment_text(analysis.sentiment)}
            </div>
            <div class="key-points">
                <strong>Key Points:</strong>
                <ul>
                    {[
                        <li key={p}>{p}</li>
                        for p in analysis.key_points
                    ]}
                </ul>
            </div>
        </div>}

        <div class="messages-log">
            <h2>Message Log ({len(messages)} total)</h2>
            {len(messages) > 0 and <div class="messages-list">
                {[
                    <div key={jid(m)} class="message-card">
                        <div class="message-header">
                            <h4>{m.title}</h4>
                            <span class={get_sentiment_class(m.sentiment)}>
                                {get_sentiment_text(m.sentiment)}
                            </span>
                        </div>
                        <p class="message-preview">{m.original_text}</p>
                        <div class="message-points">
                            {[
                                <span key={p} class="point">{p}</span>
                                for p in m.key_points
                            ]}
                        </div>
                    </div>
                    for m in messages
                ]}
            </div> or <p class="no-messages">No messages yet. Paste a guest message above to get started.</p>}
        </div>
    </div>
}
