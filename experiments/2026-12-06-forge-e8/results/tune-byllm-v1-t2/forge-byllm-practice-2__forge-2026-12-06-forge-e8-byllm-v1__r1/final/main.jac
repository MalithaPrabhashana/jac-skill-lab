import from store { triage_message, add_message, list_messages, delete_message, Brief, Message }
import from "@jac/runtime" {
    jacSignup, jacLogin, jacLogout, jacIsLoggedIn,
    SignupResult, ChangeEvent, FormEvent
}

def:pub LoginForm(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1>Guest Message Triage</h1>
        <p>Log in to get started</p>
        <div style={{"marginBottom": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "10px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "boxSizing": "border-box"}}/>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <button onClick={lambda { signUp(); }} style={{"marginRight": "10px", "padding": "8px 16px"}}>
            Sign up
        </button>
        <button onClick={lambda { logIn(); }} style={{"padding": "8px 16px"}}>
            Log in
        </button>
    </div>
}

def:pub TriageForm(onAdd: Callable[[], None]) -> JsxElement {
    has message_text: str = "",
        is_triaging: bool = False,
        last_brief: Brief | None = None,
        error: str = "";

    async def analyze_message {
        is_triaging = True;
        error = "";
        message_text_stripped = message_text.strip();
        if not message_text_stripped {
            error = "Please enter a message";
            is_triaging = False;
            return;
        }

        brief: Brief | None = None;
        try {
            brief = await triage_message(message_text_stripped);
        } except Exception as e {
            error = f"Triage failed: {str(e)}";
            is_triaging = False;
            return;
        }

        if brief is None {
            error = "Failed to analyze message";
            is_triaging = False;
            return;
        }

        last_brief = brief;
        is_triaging = False;
    }

    async def save_message {
        if last_brief is None { return; }
        result: Message | None = None;
        result = await add_message(
            message_text.strip(),
            last_brief.title,
            last_brief.bullets,
            last_brief.tone.name.lower()
        );
        if result is None {
            error = "Failed to save message";
            return;
        }
        message_text = "";
        last_brief = None;
        await onAdd();
    }

    <div style={{"padding": "20px", "borderBottom": "1px solid #ccc"}}>
        <h2>Triage a Message</h2>
        <textarea placeholder="Paste guest message here..." value={message_text}
            onChange={lambda (e: ChangeEvent) { message_text = e.target.value; }}
            style={{
                "width": "100%",
                "padding": "10px",
                "marginBottom": "10px",
                "minHeight": "100px",
                "fontFamily": "monospace",
                "boxSizing": "border-box"
            }}/>
        {error and <p style={{"color": "red"}}>{error}</p>}

        {last_brief is None and
            <button onClick={lambda { analyze_message(); }}
                disabled={is_triaging}
                style={{"padding": "8px 16px", "cursor": "pointer"}}>
                {is_triaging and "Analyzing..."}
                {not is_triaging and "Analyze"}
            </button>
        }

        {last_brief is not None and
            <BriefDisplay brief={last_brief} onSave={save_message} onCancel={lambda { last_brief = None; }}/>
        }
    </div>
}

def:pub BriefDisplay(brief: Brief, onSave: Callable[[], None], onCancel: Callable[[], None]) -> JsxElement {
    tone_color: str = "gray";
    if brief.tone.name.lower() == "positive" { tone_color = "green"; }
    if brief.tone.name.lower() == "negative" { tone_color = "red"; }

    <div style={{"backgroundColor": "#f5f5f5", "padding": "15px", "borderRadius": "4px", "marginBottom": "10px"}}>
        <h3>{brief.title}</h3>
        <p><strong>Tone:</strong> <span style={{"color": tone_color}}>{brief.tone.name}</span></p>
        <div>
            <strong>Key Points:</strong>
            <ul>
                {[
                    <li>{point}</li>
                    for point in brief.bullets
                ]}
            </ul>
        </div>
        <button onClick={onSave} style={{"marginRight": "10px", "padding": "8px 16px", "backgroundColor": "green", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
            Save
        </button>
        <button onClick={onCancel} style={{"padding": "8px 16px", "cursor": "pointer"}}>
            Cancel
        </button>
    </div>
}

def:pub MessageCard(message: Message, onDelete: Callable[[], None]) -> JsxElement {
    border_color: str = "gray";
    if message.tone == "positive" { border_color = "green"; }
    if message.tone == "negative" { border_color = "red"; }

    <div style={{
        "backgroundColor": "#f9f9f9",
        "padding": "12px",
        "marginBottom": "10px",
        "borderLeft": "4px solid " + border_color,
        "borderRadius": "4px"
    }}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
            <div>
                <h4 style={{"margin": "0 0 8px 0"}}>{message.title}</h4>
                <p style={{"margin": "0 0 8px 0", "fontSize": "0.9em", "color": "#666"}}>Tone: <strong>{message.tone}</strong></p>
                <div style={{"backgroundColor": "white", "padding": "8px", "borderRadius": "4px", "marginBottom": "8px"}}>
                    <strong>Key Points:</strong>
                    <ul style={{"margin": "4px 0", "paddingLeft": "20px"}}>
                        {[
                            <li style={{"fontSize": "0.9em"}}>{pt}</li>
                            for pt in message.bullets
                        ]}
                    </ul>
                </div>
                <details style={{"fontSize": "0.9em", "color": "#999"}}>
                    <summary>View original message</summary>
                    <p style={{"backgroundColor": "white", "padding": "8px", "marginTop": "8px", "borderRadius": "4px", "whiteSpace": "pre-wrap"}}>{message.original_text}</p>
                </details>
            </div>
            <button onClick={onDelete}
                style={{"padding": "4px 8px", "backgroundColor": "#ffcccc", "border": "1px solid #ff9999", "borderRadius": "4px", "cursor": "pointer"}}>
                Delete
            </button>
        </div>
    </div>
}

def:pub MessageLog -> JsxElement {
    has messages: list[Message] = [],
        loading: bool = True;

    can with entry { load_messages(); }

    async def load_messages {
        messages = await list_messages();
        loading = False;
    }

    async def delete_msg(msg_id: str) {
        ok: bool = False;
        ok = await delete_message(msg_id);
        if ok {
            await load_messages();
        }
    }

    <div style={{"padding": "20px"}}>
        <h2>Message Log</h2>
        {loading and <p>Loading...</p>}
        {not loading and len(messages) == 0 and <p>No messages triaged yet.</p>}
        {not loading and len(messages) > 0 and
            <div>
                {[
                    <MessageCard key={jid(m)} message={m} onDelete={lambda { delete_msg(jid(m)); }}/>
                    for m in messages
                ]}
            </div>
        }
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    async def handle_login {
        loggedIn = True;
    }

    async def logout {
        await jacLogout();
        loggedIn = False;
    }

    if loggedIn {
        return <div style={{"fontFamily": "sans-serif", "maxWidth": "900px", "margin": "0 auto"}}>
            <div style={{"backgroundColor": "#2c3e50", "color": "white", "padding": "16px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Guest Message Triage</h1>
                <button onClick={lambda { logout(); }}
                    style={{"padding": "8px 16px", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
            <TriageForm onAdd={lambda {  }}/>
            <MessageLog/>
        </div>;
    }
    return <LoginForm onDone={handle_login}/>;
}
