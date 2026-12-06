import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Message, add_message, list_messages, remove_message }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has isLoading: bool = False;

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        messages = await list_messages();
    }

    async def triage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter a message";
            return;
        }
        isLoading = True;
        error = "";
        success = "";
        result: Message | None = None;
        result = await add_message(text);
        isLoading = False;
        if result is None {
            error = "Failed to process message";
            return;
        }
        success = "Message triaged and added to log";
        text = "";
        await load();
    }

    async def deleteMessage(id: str) {
        ok: bool = False;
        ok = await remove_message(id);
        if ok {
            await load();
        }
    }

    btnBg: str = "#95a5a6" if isLoading else "#3498db";
    btnCursor: str = "not-allowed" if isLoading else "pointer";
    btnText: str = "Analyzing..." if isLoading else "Triage Message";

    <div>
        <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
            <h2>Triage a Message</h2>
            <form onSubmit={triage} style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
                <div>
                    <label style={{"display": "block", "marginBottom": "0.5rem", "fontWeight": "bold"}}>Paste guest message:</label>
                    <textarea
                        placeholder="Paste the guest message here..."
                        value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        style={{"width": "100%", "minHeight": "100px", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ddd", "fontFamily": "inherit", "boxSizing": "border-box"}}
                    />
                </div>
                {error and <p style={{"color": "#e74c3c", "margin": "0"}}>{error}</p>}
                {success and <p style={{"color": "#27ae60", "margin": "0"}}>{success}</p>}
                <button
                    type="submit"
                    disabled={isLoading}
                    style={{"padding": "0.75rem 1.5rem", "backgroundColor": btnBg, "color": "white", "border": "none", "borderRadius": "4px", "cursor": btnCursor, "fontWeight": "bold"}}
                >
                    {btnText}
                </button>
            </form>
        </div>

        <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
            <h2>Message Log ({len(messages)} messages)</h2>
            {len(messages) == 0 and <p style={{"color": "#7f8c8d"}}>No messages triaged yet. Start by pasting a guest message above.</p>}
            {len(messages) > 0 and <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(m)} style={{"padding": "1rem", "marginBottom": "0.75rem", "backgroundColor": "#f8f9fa", "borderLeft": "4px solid " + get_tone_color(m.tone), "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 0.5rem 0", "color": "#2c3e50"}}>{m.title}</h3>
                                <div style={{"display": "flex", "gap": "0.5rem", "marginBottom": "0.5rem"}}>
                                    <span style={{"display": "inline-block", "padding": "0.25rem 0.75rem", "backgroundColor": get_tone_bg_color(m.tone), "color": "white", "borderRadius": "20px", "fontSize": "0.85rem", "fontWeight": "bold"}}>
                                        {m.tone.upper()}
                                    </span>
                                </div>
                                <ul style={{"margin": "0.5rem 0", "paddingLeft": "1.5rem"}}>
                                    {[<li key={point} style={{"marginBottom": "0.25rem"}}>{point}</li> for point in m.bullets]}
                                </ul>
                                <details style={{"marginTop": "0.75rem"}}>
                                    <summary style={{"cursor": "pointer", "color": "#3498db", "fontWeight": "bold"}}>View original message</summary>
                                    <p style={{"backgroundColor": "#ecf0f1", "padding": "0.75rem", "borderRadius": "4px", "marginTop": "0.5rem", "whiteSpace": "preWrap"}}>{m.original}</p>
                                </details>
                            </div>
                            <button
                                onClick={lambda { deleteMessage(jid(m)); }}
                                style={{"padding": "0.5rem 1rem", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginLeft": "1rem", "whiteSpace": "noWrap"}}
                            >
                                Delete
                            </button>
                        </div>
                    </li>
                    for m in messages
                ]}
            </ul>}
        </div>
    </div>
}

def get_tone_color(tone: str) -> str {
    if tone == "positive" { return "#27ae60"; }
    if tone == "negative" { return "#e74c3c"; }
    return "#3498db";
}

def get_tone_bg_color(tone: str) -> str {
    if tone == "positive" { return "#27ae60"; }
    if tone == "negative" { return "#e74c3c"; }
    return "#3498db";
}
