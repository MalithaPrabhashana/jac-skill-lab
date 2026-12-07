import from "@jac/runtime" { Link }
import from store { MessageCard, shared_with_me }

def:pub SharedPage -> JsxPage {
    has messages: list[MessageCard] = [];

    can with entry {
        load();
    }

    async def load {
        messages = await shared_with_me();
    }

    <div>
        <h1>Shared with me</h1>
        <ul>
            {[<li key={m.id}>
                <Link to={f"/shared/{m.id}"}>{m.title} - {m.tone}</Link>
            </li> for m in messages]}
        </ul>
        {<p>Nothing has been shared with you yet.</p> if not messages else None}
    </div>
}
