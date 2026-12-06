import from "@jac/runtime" { Link }
import from store { Feedback, submit_feedback, get_feedbacks, Tone }

def:pub IndexPage -> JsxPage {
    has feedbacks: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry {
        load();
    }

    async def load {
        feedbacks = await get_feedbacks();
    }

    async def submit {
        if not text.strip() {
            error = "Please enter feedback text";
            return;
        }

        loading = True;
        error = "";

        result: Feedback | None = None;
        result = await submit_feedback(text);

        loading = False;

        if result is None {
            error = "Failed to analyze feedback. Please try again.";
            return;
        }

        text = "";
        await load();
    }

    def tone_badge(tone: Tone) -> str {
        if tone == Tone.POSITIVE { return "positive"; }
        if tone == Tone.NEGATIVE { return "negative"; }
        return "neutral";
    }

    <div class="page">
        <div class="form-section">
            <h2>Add Feedback</h2>
            <div>
                <textarea placeholder="Paste customer feedback here..." value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    rows={5}/>
                {<p class="error">{error}</p> if error else <></>}
                <button onClick={lambda { submit(); }} disabled={loading}>
                    {("Analyzing..." if loading else "Analyze")}
                </button>
            </div>
        </div>

        <div class="log-section">
            <h2>Feedback Log ({len(feedbacks)})</h2>
            {<p class="empty">No feedback yet. Add some above!</p> if len(feedbacks) == 0 else <></>}
            <div class="feedbacks">
                {[
                    <div key={jid(f)} class="feedback-card">
                        <div class="feedback-header">
                            <h3>{f.subject}</h3>
                            <span class={"tone-badge tone-" + tone_badge(f.tone)}>{f.tone.name.lower()}</span>
                        </div>
                        <ul class="points">
                            {[<li key={p}>{p}</li> for p in f.points]}
                        </ul>
                        <p class="original">Original: {f.text}</p>
                    </div>
                    for f in feedbacks
                ]}
            </div>
        </div>

        <style>{"""
            .page {
                max-width: 1200px;
                margin: 0 auto;
                padding: 20px;
            }

            .form-section, .log-section {
                background: white;
                padding: 20px;
                border-radius: 8px;
                margin-bottom: 20px;
                box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            }

            .form-section h2, .log-section h2 {
                margin-top: 0;
                margin-bottom: 15px;
                font-size: 18px;
                color: #333;
            }

            form {
                display: flex;
                flex-direction: column;
                gap: 12px;
            }

            textarea {
                padding: 12px;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-family: inherit;
                font-size: 14px;
                resize: vertical;
            }

            textarea:focus {
                outline: none;
                border-color: #4CAF50;
                box-shadow: 0 0 0 2px rgba(76, 175, 80, 0.1);
            }

            button {
                padding: 10px 16px;
                background: #4CAF50;
                color: white;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                font-size: 14px;
                font-weight: 500;
            }

            button:hover:not(:disabled) {
                background: #45a049;
            }

            button:disabled {
                opacity: 0.6;
                cursor: not-allowed;
            }

            .error {
                color: #d32f2f;
                font-size: 13px;
                margin: 0;
            }

            .empty {
                text-align: center;
                color: #999;
                padding: 20px;
            }

            .feedbacks {
                display: flex;
                flex-direction: column;
                gap: 12px;
            }

            .feedback-card {
                border: 1px solid #e0e0e0;
                border-radius: 6px;
                padding: 15px;
                background: #fafafa;
            }

            .feedback-header {
                display: flex;
                justify-content: space-between;
                align-items: start;
                margin-bottom: 10px;
                gap: 12px;
            }

            .feedback-header h3 {
                margin: 0;
                font-size: 15px;
                color: #333;
                flex: 1;
            }

            .tone-badge {
                padding: 4px 8px;
                border-radius: 12px;
                font-size: 12px;
                font-weight: 600;
                white-space: nowrap;
            }

            .tone-positive {
                background: #c8e6c9;
                color: #2e7d32;
            }

            .tone-negative {
                background: #ffcccc;
                color: #d32f2f;
            }

            .tone-neutral {
                background: #f0f0f0;
                color: #666;
            }

            .points {
                margin: 10px 0;
                padding-left: 20px;
            }

            .points li {
                font-size: 13px;
                color: #555;
                margin-bottom: 6px;
            }

            .original {
                font-size: 12px;
                color: #999;
                margin: 10px 0 0;
                padding: 8px;
                background: white;
                border-left: 2px solid #ddd;
                padding-left: 12px;
            }

            @media (max-width: 768px) {
                .page {
                    padding: 12px;
                }
                .form-section, .log-section {
                    padding: 15px;
                }
                .feedback-header {
                    flex-direction: column;
                }
            }
        """}</style>
    </div>
}
