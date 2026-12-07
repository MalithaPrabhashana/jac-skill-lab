import from "@jac/runtime" { Link }
import from store { SharedMessage, list_shared_messages }

def:pub SharedPage -> JsxPage {
    has messages: list[SharedMessage] = [];

    can with entry { load(); }

    async def load {
        messages = await list_shared_messages();
    }

    <div>
        <h1>Messages Shared With Me</h1>

        <ul>
            {[
                <li key={jid(m)}>
                    <strong>{m.title}</strong>
                    <span>[{m.sentiment}]</span>
                    <ul>
                        {[<li key={idx}>{kp}</li> for idx in range(len(m.key_points)) for kp in [m.key_points[idx]]]}
                    </ul>
                    <div>
                        {m.text if len(m.text) <= 100 else m.text[:100] + "..."}
                    </div>
                </li>
                for m in messages
            ]}
        </ul>
        {not messages and <p>No messages have been shared with you yet.</p>}
    </div>
}
