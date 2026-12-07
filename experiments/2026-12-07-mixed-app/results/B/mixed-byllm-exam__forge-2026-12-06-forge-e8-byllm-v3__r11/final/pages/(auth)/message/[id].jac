import from "@jac/runtime" { Link, useParams }
import from store { Message, get_message, get_my_username }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None,
        username: str | None = None;

    params = useParams();
    messageId: str = params["id"];

    can with [messageId] entry { load(); }

    async def load {
        username = await get_my_username();
        if username is not None {
            message = await get_message(messageId, username);
        }
    }

    <div style={{"padding": "1rem"}}>
        {message is None and <div>
            <p>Message not found or you don't have access.</p>
            <Link to="/">Back to inbox</Link>
        </div>}
        {message is not None and <div style={{"maxWidth": "900px", "margin": "0 auto"}}>
            <Link to="/">Back to inbox</Link>
            <div style={{"marginTop": "1rem", "border": "1px solid #ddd", "padding": "1rem", "borderRadius": "8px"}}>
                <h2>{message.title}</h2>
                <p style={{"margin": "0.5rem 0", "fontSize": "0.95em", "color": "#666"}}>
                    From: <strong>{message.owner_username}</strong> | Tone: <strong>{message.tone}</strong>
                </p>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "1rem", "borderRadius": "4px", "margin": "1rem 0", "borderLeft": "4px solid #0066cc"}}>
                    <p style={{"whiteSpace": "preWrap", "lineHeight": "1.5"}}>{message.text}</p>
                </div>
                <div style={{"margin": "1rem 0"}}>
                    <strong>Key points:</strong>
                    <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                        {[<li key={i}>{message.bullets[i]}</li> for i in range(len(message.bullets))]}
                    </ul>
                </div>
            </div>
        </div>}
    </div>
}
