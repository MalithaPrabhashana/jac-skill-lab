import from "@jac/runtime" { Link, useParams }
import from store { MessageView, get_shared_message }

def:pub SharedMessagePage -> JsxPage {
    has message: MessageView | None = None;

    params = useParams();
    message_id: str = params["id"];

    can with [message_id] entry {
        load();
    }

    async def load {
        message = await get_shared_message(message_id);
    }

    <div>
        <Link to="/shared">Shared with me</Link>
        <h1>{message.title if message else "Not found"}</h1>
        <p>Tone: {message.tone if message else ""}</p>
        <ul>
            {[<li key={f"b{i}"}>{message.bullets[i]}</li> for i in range(len(message.bullets))] if message else []}
        </ul>
        <p>{message.raw if message else ""}</p>
    </div>
}
