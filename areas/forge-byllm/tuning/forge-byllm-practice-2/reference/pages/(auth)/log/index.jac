import from "@jac/runtime" { Link }
import from store { MessageCard, add_message, list_messages }

def:pub LogPage -> JsxPage {
    has messages: list[MessageCard] = [],
        text: str = "",
        error: str = "",
        busy: bool = False;

    can with entry {
        load();
    }

    async def load {
        messages = await list_messages();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: MessageCard | None = None;
        busy = True;
        error = "";
        made = await add_message(text);
        busy = False;
        if made is None {
            error = "Paste a guest message first";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <h1>Guest log</h1>
        <form onSubmit={add}>
            <textarea
                value={text}
                placeholder="Paste a guest's message"
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit" disabled={busy}>{"Triaging..." if busy else "Triage"}</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={m.id}>
                <Link to={f"/log/{m.id}"}>{m.title} - {m.tone}</Link>
            </li> for m in messages]}
        </ul>
        {<p>No guest messages yet.</p> if not messages else None}
    </div>
}
