import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Summary, add_summary, list_summaries, remove_summary }

def:pub MainPage -> JsxPage {
    has summaryList: list[Summary] = [],
        userInput: str = "",
        isProcessing: bool = False,
        errorMsg: str = "";

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() {
            nav("/login");
        } else {
            load();
        }
    }

    async def load {
        summaryList = await list_summaries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not userInput.strip() {
            errorMsg = "Please paste some text";
            return;
        }
        isProcessing = True;
        errorMsg = "";
        made: Summary | None = None;
        made = await add_summary(userInput);
        isProcessing = False;
        if made is None {
            errorMsg = "Could not summarize";
            return;
        }
        userInput = "";
        await load();
    }

    async def deleteItem(id: str) {
        await remove_summary(id);
        await load();
    }

    <div class="app-container">
        <div class="form-section">
            <h2>Paste text to summarize</h2>
            <form onSubmit={submit}>
                <textarea
                    placeholder="Paste an email, article, or meeting notes here..."
                    value={userInput}
                    onChange={lambda (e: ChangeEvent) { userInput = e.target.value; }}
                    disabled={isProcessing}
                />
                {errorMsg and <p class="error">{errorMsg}</p>}
                <button type="submit" disabled={isProcessing}>
                    {"Summarizing..." if isProcessing else "Summarize"}
                </button>
            </form>
        </div>

        <div class="summaries-section">
            <h2>Your summaries</h2>
            {len(summaryList) == 0 and <p class="empty">No summaries yet. Paste something above!</p>}
            <div class="summaries-list">
                {[
                    <div key={jid(s)} class="summary-card">
                        <div class="summary-header">
                            <h3>{s.title}</h3>
                            <span class={f"tone tone-{s.tone}"}>{s.tone}</span>
                        </div>
                        <ul class="bullets">
                            {[<li>{b}</li> for b in s.bullets]}
                        </ul>
                        <button class="delete-btn" onClick={lambda { deleteItem(jid(s)); }}>Delete</button>
                    </div>
                    for s in summaryList
                ]}
            </div>
        </div>
    </div>
}
