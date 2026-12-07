import from store { Feedback, process_feedback, ListFeedback }

def:pub Home -> JsxPage {
    has feedback_list: list[Feedback] = [];
    has input_text: str = "";
    has error: str = "";
    has loading: bool = False;
    has result: Feedback | None = None;

    can with entry { load(); }

    async def load {
        res = root spawn ListFeedback();
        feedback_list = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        result = None;

        result = await process_feedback(input_text);
        loading = False;

        if result is None {
            error = "Could not process feedback, try again";
            return;
        }

        input_text = "";
        await load();
    }

    <div>
        <h2>Submit Feedback</h2>
        <form onSubmit={submit}>
            <label>Paste customer message:</label>
            <textarea value={input_text}
                onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                placeholder="Paste the customer's email or text message here..."
                rows={4}/>
            {loading and <button type="submit" disabled={True}>Processing...</button>}
            {not loading and <button type="submit" disabled={False}>Analyze</button>}
        </form>
        {error and <p>{error}</p>}

        {result and <div>
            <h3>{result.subject}</h3>
            <p><strong>Sentiment:</strong>
                {str(result.sentiment) == "1" and "😊 POSITIVE"}
                {str(result.sentiment) == "2" and "😞 NEGATIVE"}
                {str(result.sentiment) == "3" and "😐 NEUTRAL"}
            </p>
            <p><strong>Key points:</strong></p>
            <ul>
                {[<li key={p}>{p}</li> for p in result.points]}
            </ul>
        </div>}

        <h2>Feedback Log</h2>
        {len(feedback_list) == 0 and <p>No feedback recorded yet. Submit your first feedback above!</p>}
        {len(feedback_list) > 0 and <ul>
            {[
                <li key={f.subject}>
                    <strong>{f.subject}</strong>
                    <p>Sentiment: <strong>
                        {str(f.sentiment) == "1" and "😊 POSITIVE"}
                        {str(f.sentiment) == "2" and "😞 NEGATIVE"}
                        {str(f.sentiment) == "3" and "😐 NEUTRAL"}
                    </strong></p>
                    <p><em>{f.text}</em></p>
                </li>
                for f in feedback_list
            ]}
        </ul>}
    </div>
}
