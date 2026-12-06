import from "@jac/runtime" { Link }
import from store { SummaryCard, add_summary, list_summaries }

def:pub SummariesPage -> JsxPage {
    has summaries: list[SummaryCard] = [],
        text: str = "",
        error: str = "",
        busy: bool = False;

    can with entry {
        load();
    }

    async def load {
        summaries = await list_summaries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: SummaryCard | None = None;
        busy = True;
        error = "";
        made = await add_summary(text);
        busy = False;
        if made is None {
            error = "Paste some text first";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <h1>My summaries</h1>
        <form onSubmit={add}>
            <textarea
                value={text}
                placeholder="Paste text to summarize"
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit" disabled={busy}>{"Summarizing..." if busy else "Summarize"}</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={s.id}>
                <Link to={f"/summaries/{s.id}"}>{s.title} - {s.tone}</Link>
            </li> for s in summaries]}
        </ul>
        {<p>You have no summaries yet.</p> if not summaries else None}
    </div>
}
