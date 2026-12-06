import from store { Summary, summarize, delete_summary, ListSummaries }

def:pub Home -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListSummaries();
        summaries = res.reports;
    }

    async def handleSummarize(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }
        loading = True;
        error = "";
        made: Summary | None = None;
        made = await summarize(text);
        loading = False;
        if made is None {
            error = "Failed to summarize. Please try again.";
            return;
        }
        text = "";
        await load();
    }

    async def handleDelete(id: str) {
        ok: bool = False;
        ok = await delete_summary(id);
        if ok {
            await load();
        }
    }

    <div>
        <style>{"""
            h1 { margin-bottom: 2rem; color: #333; }
            .form-section {
                background: white;
                padding: 2rem;
                border-radius: 8px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1);
                margin-bottom: 2rem;
            }
            textarea {
                width: 100%;
                min-height: 150px;
                padding: 1rem;
                border: 1px solid #ddd;
                border-radius: 4px;
                font: inherit;
                font-family: system-ui, sans-serif;
                resize: vertical;
            }
            textarea:focus { outline: none; border-color: #3498db; box-shadow: 0 0 0 3px rgba(52,152,219,0.1); }
            .button-group {
                display: flex;
                gap: 1rem;
                margin-top: 1rem;
            }
            button {
                padding: 0.75rem 1.5rem;
                background: #3498db;
                color: white;
                border: none;
                border-radius: 4px;
                font: inherit;
                font-weight: bold;
                cursor: pointer;
            }
            button:hover { background: #2980b9; }
            button:disabled { background: #95a5a6; cursor: not-allowed; }
            .error { color: #e74c3c; margin-top: 1rem; }
            .summaries-list {
                display: grid;
                gap: 1rem;
            }
            .summary-card {
                background: white;
                padding: 1.5rem;
                border-radius: 8px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1);
                border-left: 4px solid #3498db;
            }
            .summary-card.positive { border-left-color: #27ae60; }
            .summary-card.negative { border-left-color: #e74c3c; }
            .summary-card.neutral { border-left-color: #95a5a6; }
            .summary-title {
                font-weight: bold;
                font-size: 1.1rem;
                margin-bottom: 0.5rem;
                color: #333;
            }
            .summary-sentiment {
                display: inline-block;
                padding: 0.25rem 0.75rem;
                border-radius: 4px;
                font-size: 0.85rem;
                font-weight: bold;
                margin-bottom: 1rem;
            }
            .summary-sentiment.positive { background: #d4edda; color: #155724; }
            .summary-sentiment.negative { background: #f8d7da; color: #721c24; }
            .summary-sentiment.neutral { background: #e2e3e5; color: #383d41; }
            .summary-points {
                margin: 1rem 0;
                padding-left: 1.5rem;
            }
            .summary-points li { margin-bottom: 0.5rem; color: #555; }
            .delete-btn {
                background: #e74c3c;
                padding: 0.5rem 1rem;
                font-size: 0.9rem;
                margin-top: 1rem;
            }
            .delete-btn:hover { background: #c0392b; }
        """}</style>
        <h1>Briefly</h1>
        <div class="form-section">
            <h2>Summarize text</h2>
            <form onSubmit={handleSummarize}>
                <textarea placeholder="Paste your text here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    disabled={loading}/>
                <div class="button-group">
                    <button type="submit" disabled={loading}>
                        Summarize
                    </button>
                </div>
            </form>
            {error and <p class="error">{error}</p>}
        </div>

        {len(summaries) > 0 and <div>
            <h2>Your summaries</h2>
            <div class="summaries-list">
                {[
                    <div key={jid(s)} class={"summary-card " + s.sentiment}>
                        <div class="summary-title">{s.title}</div>
                        <div class={"summary-sentiment " + s.sentiment}>{s.sentiment}</div>
                        <div class="summary-points">
                            <ul>
                                {[<li key={p}>{p}</li> for p in s.points]}
                            </ul>
                        </div>
                        <button class="delete-btn" onClick={lambda { handleDelete(jid(s)); }}>Delete</button>
                    </div>
                    for s in summaries
                ]}
            </div>
        </div>}
    </div>
}
