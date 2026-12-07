import from store_api { add_summary, list_summaries, remove_summary }
import from models { Summary, Sentiment }

def:pub HomePage -> JsxPage {
    has summaries: list[Summary] = [],
        text: str = "",
        error: str = "",
        isLoading: bool = False;

    can with entry { load(); }

    async def load {
        summaries = await list_summaries();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter some text";
            return;
        }

        isLoading = True;
        error = "";

        made: Summary | None = None;
        made = await add_summary(text);

        isLoading = False;

        if made is None {
            error = "Failed to summarize";
            return;
        }

        text = "";
        await load();
    }

    async def delete(id: str) {
        ok: bool = False;
        ok = await remove_summary(id);
        if ok { await load(); }
    }

    <div>
        <h1>Briefly</h1>
        <form onSubmit={submit}>
            <h2>Summarize Text</h2>
            <textarea placeholder="Paste your text here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit" disabled={isLoading}>
                {isLoading and "Analyzing..."} {not isLoading and "Summarize"}
            </button>
            {error and <p>{error}</p>}
        </form>

        <div>
            <h2>Your Summaries ({len(summaries)})</h2>
            {len(summaries) == 0 and <p>No summaries yet.</p>}
            {[
                <div key={jid(s)}>
                    <h3>{s.title}</h3>
                    <p>Sentiment: {s.sentiment}</p>
                    <ul>
                        {[<li key={p}>{p}</li> for p in s.points]}
                    </ul>
                    <button onClick={lambda { delete(jid(s)); }}>Delete</button>
                </div>
                for s in summaries
            ]}
        </div>
    </div>
}
