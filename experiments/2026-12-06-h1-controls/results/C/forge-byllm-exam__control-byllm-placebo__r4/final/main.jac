import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

node Feedback {
    has text: str;
    has subject: str;
    has main_points: list[str];
    has sentiment: Sentiment;
    has created_at: int;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    return root ++> Feedback(
        text=text.strip(),
        subject="Customer feedback",
        main_points=[],
        sentiment=Sentiment.NEUTRAL,
        created_at=0
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect delete_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();
    has feedback_list: list[Feedback] = [];
    has text: str = "";
    has error: str = "";
    has success: str = "";
    has loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def submit_feedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        success = "";
        f: Feedback | None = None;
        f = await add_feedback(text);
        loading = False;
        if f is None {
            error = "Could not save feedback";
            return;
        }
        success = "Feedback saved";
        text = "";
        await load();
    }

    async def remove_feedback(id: str) {
        ok = await delete_feedback(id);
        if ok { await load(); }
    }

    def sentiment_emoji(s: Sentiment) -> str {
        if s == Sentiment.POSITIVE { return "👍"; }
        elif s == Sentiment.NEGATIVE { return "👎"; }
        else { return "😐"; }
    }

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; }} />;
    }

    <div style={{"maxWidth": "800px", "margin": "0 auto", "padding": "20px", "fontFamily": "system-ui", "fontSize": "16px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "marginBottom": "30px", "alignItems": "center"}}>
            <h1 style={{"margin": "0"}}>Feedback Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; }} style={{"padding": "8px 16px", "cursor": "pointer"}}>
                Log out
            </button>
        </div>

        <form onSubmit={submit_feedback} style={{"marginBottom": "30px"}}>
            <label style={{"display": "block", "marginBottom": "8px", "fontWeight": "500"}}>Paste customer feedback here</label>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste email or message text..."
                style={{"width": "100%", "minHeight": "120px", "padding": "12px", "border": "1px solid #ccc", "borderRadius": "4px", "fontFamily": "monospace", "fontSize": "14px", "boxSizing": "border-box"}}
                disabled={loading} />
            <button type="submit" disabled={loading} style={{"marginTop": "12px", "padding": "10px 20px", "cursor": "pointer"}}>
                {loading and "Analyzing..."}
                {not loading and "Analyze"}
            </button>
        </form>

        {error and <p style={{"color": "#d32f2f"}}>{error}</p>}
        {success and <p style={{"color": "#388e3c"}}>{success}</p>}

        {len(feedback_list) == 0 and <p style={{"color": "#666"}}>No feedback yet. Paste the first message above.</p>}

        {len(feedback_list) > 0 and <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
            {[
                <li key={jid(f)} style={{"marginBottom": "20px", "padding": "16px", "border": "1px solid #ddd", "borderRadius": "6px", "backgroundColor": "#fafafa"}}>
                    <div style={{"marginBottom": "12px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "12px"}}>
                            <h3 style={{"margin": "0", "fontSize": "16px", "fontWeight": "600"}}>{f.subject}</h3>
                            <button onClick={lambda { remove_feedback(jid(f)); }} style={{"padding": "4px 8px", "cursor": "pointer", "fontSize": "12px"}}>
                                Delete
                            </button>
                        </div>
                        <span style={{"display": "inline-block", "padding": "4px 8px", "backgroundColor": "#e8f5e9", "borderRadius": "3px", "fontSize": "13px"}}>
                            {sentiment_emoji(f.sentiment)} {f.sentiment}
                        </span>
                    </div>
                    <details style={{"fontSize": "13px", "color": "#666"}}>
                        <summary style={{"cursor": "pointer", "marginBottom": "8px", "fontWeight": "500"}}>View message</summary>
                        <p style={{"margin": "8px 0 0 0", "whiteSpace": "pre-wrap", "lineHeight": "1.5", "fontSize": "13px"}}>{f.text}</p>
                    </details>
                </li>
                for f in feedback_list
            ]}
        </ul>}
    </div>
}

def Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "";
    has password: str = "";
    has error: str = "";
    has loading: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Enter username and password";
            return;
        }
        loading = True;
        ok: bool = False;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Enter username and password";
            return;
        }
        loading = True;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "30px", "border": "1px solid #ddd", "borderRadius": "8px", "backgroundColor": "#fafafa", "fontFamily": "system-ui", "fontSize": "16px"}}>
        <h1 style={{"textAlign": "center", "marginBottom": "24px", "fontSize": "24px"}}>Feedback Log</h1>
        <div style={{"marginBottom": "16px"}}>
            <label style={{"display": "block", "marginBottom": "6px", "fontSize": "14px", "fontWeight": "500"}}>Username</label>
            <input type="text" placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "14px", "boxSizing": "border-box"}}
                disabled={loading} />
        </div>
        <div style={{"marginBottom": "16px"}}>
            <label style={{"display": "block", "marginBottom": "6px", "fontSize": "14px", "fontWeight": "500"}}>Password</label>
            <input type="password" placeholder="Password (8+ characters)" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "14px", "boxSizing": "border-box"}}
                disabled={loading} />
        </div>
        {error and <p style={{"color": "#d32f2f", "fontSize": "14px"}}>{error}</p>}
        <div style={{"display": "flex", "gap": "12px", "marginBottom": "12px"}}>
            <button onClick={lambda { signUp(); }} disabled={loading} style={{"flex": "1", "padding": "10px", "cursor": "pointer", "fontWeight": "500"}}>
                {loading and "Working..."}
                {not loading and "Sign up"}
            </button>
            <button onClick={lambda { logIn(); }} disabled={loading} style={{"flex": "1", "padding": "10px", "cursor": "pointer", "fontWeight": "500"}}>
                {loading and "Working..."}
                {not loading and "Log in"}
            </button>
        </div>
    </div>
}
