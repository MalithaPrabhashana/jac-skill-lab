import from "@jac/runtime" { Outlet }
import from store { Message, add_message, ListMessages }

def:pub Home -> JsxPage {
    has text: str = "";
    has error: str = "";
    has last_result: Message | None = None;
    has messages: list[Message] = [];
    has loading: bool = False;

    can with entry { load_messages(); }

    async def load_messages {
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste a message";
            return;
        }
        loading = True;
        error = "";
        last_result = None;

        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Could not process message";
            loading = False;
            return;
        }

        last_result = made;
        text = "";
        await load_messages();
        loading = False;
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto"}}>
        <h2>Triage a Message</h2>
        <form onSubmit={submit} style={{"marginBottom": "2rem"}}>
            <textarea
                placeholder="Paste the guest message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "height": "120px", "padding": "0.5rem", "fontSize": "1rem", "fontFamily": "monospace"}}
                disabled={loading}
            />
            <button
                type="submit"
                style={{"marginTop": "0.5rem", "padding": "0.5rem 1rem", "cursor": "pointer", "fontSize": "1rem"}}
                disabled={loading}
            >{loading and "Analyzing..." or "Analyze"}</button>
        </form>

        {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}

        {last_result and <div style={{"backgroundColor": "#f0f8ff", "padding": "1rem", "borderRadius": "4px", "marginBottom": "2rem", "borderLeft": "4px solid #0066cc"}}>
            <h3 style={{"marginTop": "0", "color": "#0066cc"}}>{last_result.title}</h3>
            <p style={{"marginBottom": "0.5rem"}}>
                <strong>Tone:</strong> <span style={{"backgroundColor": last_result.tone == "positive" and "#c8e6c9" or (last_result.tone == "negative" and "#ffcdd2" or "#fff9c4"), "padding": "0.25rem 0.5rem", "borderRadius": "3px"}}>
                    {last_result.tone.upper()}
                </span>
            </p>
            <strong>Key points:</strong>
            <ul>
                {[<li key={i}>{last_result.bullets[i]}</li> for i in range(len(last_result.bullets))]}
            </ul>
        </div>}

        <h2>Message Log</h2>
        <div style={{"backgroundColor": "#f9f9f9", "borderRadius": "4px", "overflow": "hidden", "border": "1px solid #ddd"}}>
            {len(messages) > 0 and <div>
                {[
                    <div key={jid(msg)} style={{"padding": "1rem", "borderBottom": "1px solid #eee", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                        <div>
                            <strong>{msg.title}</strong>
                            <span style={{"marginLeft": "1rem", "padding": "0.25rem 0.5rem", "backgroundColor": msg.tone == "positive" and "#c8e6c9" or (msg.tone == "negative" and "#ffcdd2" or "#fff9c4"), "borderRadius": "3px", "fontSize": "0.85rem"}}>
                                {msg.tone.upper()}
                            </span>
                        </div>
                    </div>
                    for msg in messages
                ]}
            </div> or <div style={{"padding": "2rem", "textAlign": "center", "color": "#999"}}>No messages triaged yet</div>}
        </div>
    </div>
}
