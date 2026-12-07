import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }
import from store { Message, add_message, list_messages, share_message, delete_message }

def:pub Login(onDone: Callable[[], None], onLoginAs: Callable[[str], None]) -> JsxElement {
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
        onLoginAs(username);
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

    <div style={{"padding": "20px", "maxWidth": "400px", "margin": "50px auto"}}>
        <h1>Team Inbox</h1>
        <div style={{"marginBottom": "15px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        </div>
        <div style={{"marginBottom": "15px"}}>
            <button onClick={lambda { signUp(); }}
                style={{"padding": "10px 20px", "marginRight": "10px", "cursor": "pointer"}}>
                Sign Up
            </button>
            <button onClick={lambda { logIn(); }}
                style={{"padding": "10px 20px", "cursor": "pointer"}}>
                Log In
            </button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}

def:pub Inbox -> JsxElement {
    has messages: list[Message] = [],
        currentUser: str = "",
        text: str = "",
        error: str = "",
        shareId: str = "",
        shareUsername: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        messages = await list_messages(currentUser);
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Message cannot be empty";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(currentUser, text);
        loading = False;
        if made is None {
            error = "Failed to add message";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        ok: bool = False;
        ok = await delete_message(id, currentUser);
        if ok {
            await load();
        }
    }

    async def share {
        if not shareUsername.strip() {
            error = "Username cannot be empty";
            return;
        }
        ok: bool = False;
        ok = await share_message(shareId, shareUsername);
        if ok {
            shareId = "";
            shareUsername = "";
            error = "";
            await load();
        } else {
            error = "Failed to share message";
        }
    }

    buttonLabel: str = "Add Message";
    if loading { buttonLabel = "Analyzing..."; }

    <div style={{"padding": "20px", "maxWidth": "900px", "margin": "0 auto", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "20px"}}>
            <h1>Team Inbox ({len(messages)})</h1>
            <button onClick={lambda {
                jacLogout();
                currentUser = "";
            }}
                style={{"padding": "8px 16px", "cursor": "pointer"}}>
                Log Out
            </button>
        </div>

        <form onSubmit={addMessage} style={{"marginBottom": "20px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <textarea placeholder="Paste customer message here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box", "fontFamily": "inherit", "minHeight": "100px"}}/>
            {error and <p style={{"color": "red", "margin": "10px 0"}}>{error}</p>}
            <button type="submit" disabled={loading}
                style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                {buttonLabel}
            </button>
        </form>

        <div style={{"display": "grid", "gap": "15px"}}>
            {[
                <div key={jid(m)} style={{"padding": "15px", "border": "1px solid #ddd", "borderRadius": "8px"}}>
                    <div style={{"marginBottom": "10px", "display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                        <div>
                            <h3 style={{"margin": "0 0 5px 0"}}>{m.title}</h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>{m.owner}</p>
                        </div>
                        <span style={{"padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": "#e2e3e5", "color": "#383d41"}}>
                            {m.tone}
                        </span>
                    </div>

                    <p style={{"margin": "10px 0", "padding": "10px", "backgroundColor": "#f9f9f9", "borderRadius": "4px", "borderLeft": "3px solid #0066cc", "color": "#333", "lineHeight": "1.5"}}>
                        {m.text}
                    </p>

                    <div style={{"marginBottom": "10px"}}>
                        <p style={{"margin": "0 0 5px 0", "fontWeight": "bold", "fontSize": "14px"}}>Key Points:</p>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[
                                <li key={b}>{b}</li>
                                for b in m.bullets
                            ]}
                        </ul>
                    </div>

                    {shareId == jid(m) and
                        <div style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "#e8f4f8", "borderRadius": "4px", "display": "flex", "gap": "10px"}}>
                            <input placeholder="Teammate username" value={shareUsername}
                                onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; }}
                                style={{"flex": "1", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ddd"}}/>
                            <button onClick={lambda { share(); }}
                                style={{"padding": "8px 12px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Share
                            </button>
                            <button onClick={lambda { shareId = ""; shareUsername = ""; }}
                                style={{"padding": "8px 12px", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Cancel
                            </button>
                        </div>
                    }

                    {shareId != jid(m) and
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button onClick={lambda { shareId = jid(m); shareUsername = ""; }}
                                style={{"flex": "1", "padding": "8px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Share with Teammate
                            </button>
                            {m.owner == currentUser and
                                <button onClick={lambda { remove(jid(m)); }}
                                    style={{"padding": "8px 16px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                    Delete
                                </button>
                            }
                        </div>
                    }
                </div>
                for m in messages
            ]}
        </div>

        {len(messages) == 0 and
            <p style={{"textAlign": "center", "color": "#999", "marginTop": "40px"}}>
                No messages yet. Add your first customer message above.
            </p>
        }
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        currentUser: str = "";

    <>{
        loggedIn and <Inbox/>
    }</> if loggedIn else
    <>{ <Login
        onDone={lambda { loggedIn = True; }}
        onLoginAs={lambda (u: str) { currentUser = u; }}
    /> }</>
}
