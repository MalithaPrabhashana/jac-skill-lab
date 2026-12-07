import from "@jac/runtime" { Link, useParams }
import from store { MessageView, get_message, share_message }

def:pub MessagePage -> JsxPage {
    has message: MessageView | None = None,
        share_username: str = "",
        share_message_text: str = "";

    params = useParams();
    message_id: str = params["id"];

    can with [message_id] entry {
        share_message_text = "";
        load();
    }

    async def load {
        message = await get_message(message_id);
    }

    async def do_share(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await share_message(message_id, share_username);
        if ok {
            share_message_text = f"Shared with {share_username}";
            share_username = "";
        } else {
            share_message_text = "Could not share - check the username";
        }
    }

    <div>
        <Link to="/inbox">All messages</Link>
        <h1>{message.title if message else "Not found"}</h1>
        <p>Tone: {message.tone if message else ""}</p>
        <ul>
            {[<li key={f"b{i}"}>{message.bullets[i]}</li> for i in range(len(message.bullets))] if message else []}
        </ul>
        <p>{message.raw if message else ""}</p>

        <h2>Share this message</h2>
        <form onSubmit={do_share}>
            <input
                value={share_username}
                placeholder="Teammate's username"
                onChange={lambda (e: ChangeEvent) { share_username = e.target.value; }}
            />
            <button type="submit">Share</button>
        </form>
        {<p>{share_message_text}</p> if share_message_text else None}
    </div>
}
