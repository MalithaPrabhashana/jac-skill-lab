import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, ChangeEvent, FormEvent }
import from store { triage_message, add_message, list_messages, remove_message, Message, TriageResult }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        showLogin: bool = not jacIsLoggedIn();

    async def handleLogout {
        jacLogout();
        loggedIn = False;
        showLogin = True;
    }

    if showLogin {
        return <Login onDone={lambda { showLogin = False; loggedIn = True; }}/>;
    }

    return <Dashboard onLogout={handleLogout}/>;
}

def:pub Login(onDone: Callable[[], None]) -> JsxElement {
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
        <h1>Rental Message Triage</h1>
        <p>Manage and analyze guest messages from your rentals</p>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
    </div>
}

def:pub Dashboard(onLogout: Callable[[], None]) -> JsxElement {
    has messages: list[Message] = [],
        messageText: str = "",
        loading: bool = False,
        error: str = "",
        success: str = "";

    can with entry { load(); }

    async def load {
        msgs: list[Message] = [];
        msgs = await list_messages();
        messages = msgs;
    }

    async def triageMessage(e: FormEvent) {
        e.preventDefault();
        if not messageText.strip() {
            error = "Please enter a message";
            return;
        }

        loading = True;
        error = "";
        success = "";

        result: TriageResult | None = None;
        result = await triage_message(messageText);
        if result is not None {
            sentiment_val: str = str(result.sentiment).lower();
            if "positive" in sentiment_val {
                sentiment_str: str = "positive";
            } elif "negative" in sentiment_val {
                sentiment_str: str = "negative";
            } else {
                sentiment_str: str = "neutral";
            }
            added: Message | None = None;
            added = await add_message(result.title, result.points, sentiment_str, messageText);
            if added is not None {
                messageText = "";
                success = "Message analyzed and saved!";
                await load();
            } else {
                error = "Failed to save message";
            }
        } else {
            error = "Failed to analyze message";
        }

        loading = False;
    }

    async def deleteMessage(id: str) {
        removed: bool = False;
        removed = await remove_message(id);
        if removed {
            await load();
        }
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>Rental Message Triage</h1>
            <button onClick={onLogout} style={{"padding": "8px 16px"}}>Log out</button>
        </div>

        <form onSubmit={triageMessage} style={{"marginBottom": "30px", "padding": "20px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
            <h2>Analyze a Message</h2>
            <textarea placeholder="Paste guest message here..." value={messageText}
                onChange={lambda (e: ChangeEvent) { messageText = e.target.value; }}
                rows={6}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "fontFamily": "monospace"}}/>
            <button type="submit" disabled={loading} style={{"padding": "10px 20px", "cursor": loading and "not-allowed" or "pointer"}}>
                {loading and "Analyzing..." or "Analyze Message"}
            </button>
        </form>

        {error and <p style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe6e6", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</p>}
        {success and <p style={{"color": "green", "padding": "10px", "backgroundColor": "#e6ffe6", "borderRadius": "4px", "marginBottom": "20px"}}>{success}</p>}

        <div style={{"marginTop": "30px"}}>
            <h2>Message Log ({len(messages)} messages)</h2>
            {len(messages) == 0 and <p style={{"color": "#666"}}>No messages yet. Paste and analyze one above!</p>}
            <div>
                {[
                    <div key={jid(m)} style={{"padding": "15px", "marginBottom": "15px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": m.sentiment == "positive" and "#e6f3e6" or (m.sentiment == "negative" and "#ffe6e6" or "#f5f5f5")}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <div style={{"flex": "1"}}>
                                <h3 style={{"margin": "0 0 8px 0"}}>{m.title}</h3>
                                <p style={{"margin": "0 0 10px 0", "fontSize": "12px", "color": "#666"}}>
                                    Sentiment: <strong>{m.sentiment}</strong>
                                </p>
                                <div style={{"marginBottom": "10px"}}>
                                    <p style={{"margin": "0 0 5px 0", "fontSize": "14px", "fontWeight": "bold"}}>Key points:</p>
                                    <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                                        {[<li key={p} style={{"marginBottom": "3px"}}>{p}</li> for p in m.points]}
                                    </ul>
                                </div>
                                <p style={{"margin": "0", "fontSize": "12px", "color": "#999", "maxHeight": "60px", "overflow": "hidden", "textOverflow": "ellipsis"}}>
                                    <strong>Original:</strong> {m.text}
                                </p>
                            </div>
                            <button onClick={lambda { deleteMessage(jid(m)); }} style={{"marginLeft": "10px", "padding": "8px 12px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for m in messages
                ]}
            </div>
        </div>
    </div>
}
