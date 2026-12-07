import from "@jac/runtime" { Link }
import from store { MessageCard, add_message, list_messages }

def:pub InboxPage -> JsxPage {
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
            error = "Paste a message first";
            return;
        }
        text = "";
        await load();
    }

    <div>
        <h1>My inbox</h1>
        <form onSubmit={add}>
            <textarea
                value={text}
                placeholder="Paste a customer message"
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit" disabled={busy}>{"Reading..." if busy else "Add to inbox"}</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={m.id}>
                <Link to={f"/inbox/{m.id}"}>{m.title} - {m.tone}</Link>
            </li> for m in messages]}
        </ul>
        {<p>Your inbox is empty.</p> if not messages else None}
    </div>
}
