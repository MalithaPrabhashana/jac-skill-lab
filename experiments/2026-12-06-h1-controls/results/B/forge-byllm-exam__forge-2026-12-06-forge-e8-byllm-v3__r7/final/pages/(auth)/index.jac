import from store { Feedback, add_feedback, list_feedback }

def:pub Home -> JsxPage {
    has feedbackList: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has isLoading: bool = False;

    can with entry { load(); }

    async def load {
        feedbackList = await list_feedback();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste some feedback";
            return;
        }
        isLoading = True;
        error = "";
        success = "";

        made: Feedback | None = None;
        made = await add_feedback(text);
        isLoading = False;

        if made is None {
            error = "Not added";
            return;
        }

        success = "Feedback added!";
        text = "";
        await load();
    }

    <div>
        <form onSubmit={add}>
            <input placeholder="Paste feedback" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit">Analyze</button>
        </form>
        {error and <p>{error}</p>}
        {success and <p>{success}</p>}

        <h2>Log</h2>
        <ul>
            {[
                <li key={jid(f)}>
                    {f.title} - {f.sentiment}
                </li>
                for f in feedbackList
            ]}
        </ul>
    </div>
}
