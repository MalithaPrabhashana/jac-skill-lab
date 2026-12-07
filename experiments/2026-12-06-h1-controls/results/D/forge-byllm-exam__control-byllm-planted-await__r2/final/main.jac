import from store { Feedback, add_feedback, ListFeedback }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        feedback: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback = (root spawn ListFeedback()).reports;
        feedback = sorted(feedback, key=lambda (f: Feedback) -> int { return -f.created_at; });
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback text";
            return;
        }
        loading = True;
        error = "";
        made = await add_feedback(text);
        if made is None {
            error = "Failed to add feedback";
            loading = False;
            return;
        }
        text = "";
        await load();
        loading = False;
    }

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; }} />;
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "system-ui"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px", "borderBottom": "1px solid #ddd", "paddingBottom": "15px"}}>
            <h1 style={{"margin": "0"}}>Feedback Log</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; }} style={{"padding": "8px 16px", "backgroundColor": "#f5f5f5", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </div>

        <form onSubmit={submit} style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px", "border": "1px solid #e0e0e0"}}>
            <label style={{"display": "block", "marginBottom": "10px", "fontWeight": "500"}}>Paste customer feedback:</label>
            <textarea
                placeholder="Enter feedback text here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={{"width": "100%", "minHeight": "100px", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "14px", "boxSizing": "border-box"}}
                disabled={loading}
            />
            <button
                type="submit"
                disabled={loading}
                style={{"marginTop": "10px", "padding": "10px 20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "500"}}
            >
                {loading and "Analyzing..."}{not loading and "Analyze"}
            </button>
        </form>

        {error and <p style={{"color": "#d32f2f", "marginBottom": "20px", "padding": "10px", "backgroundColor": "#ffebee", "borderRadius": "4px"}}>{error}</p>}

        <div>
            <h2 style={{"marginTop": "0", "marginBottom": "15px", "fontSize": "18px", "color": "#333"}}>All feedback ({len(feedback)})</h2>
            {len(feedback) == 0 and <p style={{"color": "#999"}}>No feedback logged yet.</p>}
            {len(feedback) > 0 and <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(f)} style={{"marginBottom": "15px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderLeft": "4px solid #0066cc", "borderRadius": "4px"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "marginBottom": "8px"}}>
                            <strong>{f.subject}</strong>
                            <span style={{"fontSize": "12px", "color": "#666", "textTransform": "uppercase", "fontWeight": "500", "backgroundColor": "#e0e0e0", "padding": "2px 8px", "borderRadius": "3px"}}>
                                {f.sentiment.lower()}
                            </span>
                        </div>
                        <ul style={{"margin": "8px 0", "paddingLeft": "20px", "fontSize": "14px", "color": "#333"}}>
                            {[
                                <li key={p} style={{"marginBottom": "4px"}}>{p}</li>
                                for p in f.points
                            ]}
                        </ul>
                        <p style={{"margin": "8px 0", "padding": "8px", "backgroundColor": "rgba(0,0,0,0.05)", "borderRadius": "3px", "fontSize": "13px", "color": "#555", "fontStyle": "italic"}}>"{f.text}"</p>
                    </li>
                    for f in feedback
                ]}
            </ul>}
        </div>
    </div>
}

def Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def logIn {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        loading = True;
        ok = await jacLogin(username, password);
        loading = False;
        if not ok {
            error = "Login failed. Check your credentials.";
            return;
        }
        onDone();
    }

    async def signUp {
        if not username.strip() or not password.strip() {
            error = "Please enter username and password";
            return;
        }
        loading = True;
        res = await jacSignup(username, password);
        loading = False;
        if res is None or not res.success {
            error = "Sign up failed. Try a different username or longer password.";
            return;
        }
        await logIn();
    }

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "100vh", "backgroundColor": "#f5f5f5", "fontFamily": "system-ui"}}>
        <div style={{"backgroundColor": "white", "padding": "40px", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"marginTop": "0", "marginBottom": "30px", "textAlign": "center", "fontSize": "24px"}}>Feedback Log</h1>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "500", "fontSize": "14px"}}>Username</label>
                <input
                    type="text"
                    placeholder="username"
                    value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    disabled={loading}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px", "boxSizing": "border-box"}}
                />
            </div>
            <div style={{"marginBottom": "20px"}}>
                <label style={{"display": "block", "marginBottom": "5px", "fontWeight": "500", "fontSize": "14px"}}>Password</label>
                <input
                    type="password"
                    placeholder="password (8+ characters)"
                    value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    disabled={loading}
                    style={{"width": "100%", "padding": "10px", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "14px", "boxSizing": "border-box"}}
                />
            </div>
            {error and <p style={{"color": "#d32f2f", "marginBottom": "20px", "padding": "10px", "backgroundColor": "#ffebee", "borderRadius": "4px", "fontSize": "14px"}}>{error}</p>}
            <button
                onClick={lambda { signUp(); }}
                disabled={loading}
                style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "backgroundColor": "#4caf50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "500"}}
            >
                {loading and "Loading..."}{not loading and "Sign up"}
            </button>
            <button
                onClick={lambda { logIn(); }}
                disabled={loading}
                style={{"width": "100%", "padding": "10px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "500"}}
            >
                {loading and "Loading..."}{not loading and "Log in"}
            </button>
        </div>
    </div>
}
