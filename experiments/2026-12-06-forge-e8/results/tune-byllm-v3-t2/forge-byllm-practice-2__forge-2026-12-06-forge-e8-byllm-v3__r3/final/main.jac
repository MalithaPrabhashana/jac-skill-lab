import from store { add_entry, list_entries, remove_entry }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

def:pub Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "";
    has password: str = "";
    has error: str = "";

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
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto"}}>
        <h2>Guest Message Triager</h2>
        <div style={{"marginBottom": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}/>
        </div>
        <div style={{"marginBottom": "10px"}}>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}/>
        </div>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();
    has entries: list[any] = [];
    has message: str = "";
    has triaged: any = None;
    has error: str = "";
    has loading: bool = False;

    can with [loggedIn] entry {
        if loggedIn { load(); }
    }

    async def load {
        entries = await list_entries();
        triaged = None;
    }

    async def triage(e: FormEvent) {
        e.preventDefault();
        if not message.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        made: any = None;
        made = await add_entry(message);
        if made is None {
            error = "Failed to triage message";
            loading = False;
            return;
        }
        triaged = made;
        message = "";
        loading = False;
        await load();
    }

    async def delete_entry(entry_id: str) {
        await remove_entry(entry_id);
        await load();
    }

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; load(); }}/>;
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>Guest Message Triager</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; }} style={{"padding": "8px 16px"}}>Log out</button>
        </div>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2>New Message</h2>
            <form onSubmit={triage}>
                <textarea
                    placeholder="Paste guest message here..."
                    value={message}
                    onChange={lambda (e: ChangeEvent) { message = e.target.value; }}
                    style={{"width": "100%", "minHeight": "120px", "padding": "10px", "fontFamily": "monospace", "marginBottom": "10px"}}
                />
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {"Triaging..." if loading else "Triage Message"}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        {triaged and <div style={{"backgroundColor": "#e8f5e9", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px", "border": "2px solid #4caf50"}}>
            <h3>Triaged Result</h3>
            <p><strong>Title:</strong> {triaged.title}</p>
            <p><strong>Sentiment:</strong> <span style={{"textTransform": "capitalize", "fontWeight": "bold", "color": {
                "positive": "#4caf50",
                "negative": "#f44336",
                "neutral": "#ff9800"
            }[triaged.sentiment]}}>{triaged.sentiment}</span></p>
            <p><strong>Key Points:</strong></p>
            <ul>
                {[
                    <li key={idx}>{triaged.bullets[idx]}</li>
                    for idx in range(len(triaged.bullets))
                ]}
            </ul>
        </div>}

        <div>
            <h2>Message Log ({len(entries)} entries)</h2>
            {len(entries) == 0 and <p style={{"color": "#999"}}>No messages triaged yet.</p>}
            {len(entries) > 0 and <div style={{"display": "flex", "flexDirection": "column", "gap": "15px"}}>
                {[
                    <div key={jid(msg)} style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                            <div style={{"flex": "1"}}>
                                <h4 style={{"margin": "0 0 8px 0"}}>{msg.title}</h4>
                                <p style={{"margin": "0 0 8px 0", "color": "#666", "fontSize": "14px"}}>
                                    Sentiment: <span style={{"textTransform": "capitalize", "fontWeight": "bold", "color": {
                                        "positive": "#4caf50",
                                        "negative": "#f44336",
                                        "neutral": "#ff9800"
                                    }[msg.sentiment]}}>{msg.sentiment}</span>
                                </p>
                                <p style={{"margin": "0 0 8px 0", "color": "#666", "fontSize": "13px", "wordBreak": "break-word"}}>
                                    {msg.message[0:150]}{"..." if len(msg.message) > 150 else ""}
                                </p>
                            </div>
                            <button onClick={lambda { delete_entry(jid(msg)); }} style={{"padding": "6px 12px", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginLeft": "10px", "whiteSpace": "nowrap"}}>
                                Delete
                            </button>
                        </div>
                    </div>
                    for msg in entries
                ]}
            </div>}
        </div>
    </div>
}
