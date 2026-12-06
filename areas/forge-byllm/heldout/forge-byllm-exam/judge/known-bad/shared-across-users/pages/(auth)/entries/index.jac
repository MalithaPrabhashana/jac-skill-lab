import from "@jac/runtime" { Link }
import from store { FeedbackCard, add_entry, list_entries }

def:pub EntriesPage -> JsxPage {
    has entries: list[FeedbackCard] = [],
        text: str = "",
        error: str = "",
        busy: bool = False;

    can with entry {
        load();
    }

    async def load {
        entries = await list_entries();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: FeedbackCard | None = None;
        busy = True;
        error = "";
        made = await add_entry(text);
        busy = False;
        if made is None {
            error = "Paste the customer's message first";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <h1>My feedback log</h1>
        <form onSubmit={add}>
            <textarea
                value={text}
                placeholder="Paste what the customer wrote"
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit" disabled={busy}>{"Logging..." if busy else "Log it"}</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={e.id}>
                <Link to={f"/entries/{e.id}"}>{e.subject} - {e.mood}</Link>
            </li> for e in entries]}
        </ul>
        {<p>You have no feedback logged yet.</p> if not entries else None}
    </div>
}
