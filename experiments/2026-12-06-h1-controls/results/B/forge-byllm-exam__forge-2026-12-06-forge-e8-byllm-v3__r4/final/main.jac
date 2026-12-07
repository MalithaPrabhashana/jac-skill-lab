import from store { Feedback, add_feedback, list_feedback, delete_feedback }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub LoginPage(onDone: Callable[[], None]) -> JsxElement {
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "system-ui"}}>
        <h1>Feedback Log</h1>
        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"padding": "8px", "fontSize": "16px"}}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"padding": "8px", "fontSize": "16px"}}/>
            <button onClick={lambda { signUp(); }} style={{"padding": "10px", "cursor": "pointer"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"padding": "10px", "cursor": "pointer"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}

def:pub FeedbackForm() -> JsxElement {
    has feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        success: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def submit {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        error = "";
        success = "";
        loading = True;

        made: Feedback | None = None;
        made = await add_feedback(text);

        loading = False;

        if made is None {
            error = "Failed to analyze feedback";
            return;
        }

        success = "Feedback added!";
        text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_feedback(id);
        await load();
    }

    def sentiment_color(sentiment: str) -> str {
        if sentiment == "positive" { return "#22c55e"; }
        if sentiment == "negative" { return "#ef4444"; }
        return "#9ca3af";
    }

    def button_bg -> str {
        if loading { return "#ccc"; }
        return "#3b82f6";
    }

    def button_cursor -> str {
        if loading { return "default"; }
        return "pointer";
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "system-ui"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>Feedback Log</h1>
            <button onClick={lambda { jacLogout(); location.reload(); }}
                style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
        </div>

        <div style={{"backgroundColor": "#f9fafb", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2 style={{"marginTop": "0"}}>Enter Customer Feedback</h2>
            <textarea value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Paste customer feedback here..."
                style={{"width": "100%", "height": "120px", "padding": "12px", "fontFamily": "monospace", "borderRadius": "4px", "border": "1px solid #d1d5db", "fontSize": "14px", "boxSizing": "border-box"}}/>
            <button onClick={lambda { submit(); }} disabled={loading}
                style={{"marginTop": "12px", "padding": "10px 20px", "backgroundColor": button_bg(), "color": "white", "border": "none", "borderRadius": "4px", "cursor": button_cursor(), "fontSize": "16px"}}>
                {"Analyzing..." if loading else "Analyze Feedback"}
            </button>
            {error and <p style={{"color": "#ef4444", "marginTop": "12px"}}>{error}</p>}
            {success and <p style={{"color": "#22c55e", "marginTop": "12px"}}>{success}</p>}
        </div>

        <div>
            <h2>Feedback Log ({len(feedback_list)} entries)</h2>
            {len(feedback_list) > 0 and
                <div style={{"display": "flex", "flexDirection": "column", "gap": "16px"}}>
                    {[
                        <div key={jid(f)} style={{"border": "1px solid #d1d5db", "borderRadius": "8px", "padding": "16px", "backgroundColor": "#fff"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "12px"}}>
                                <div style={{"flex": "1"}}>
                                    <h3 style={{"margin": "0 0 8px 0", "color": "#1f2937"}}>{f.subject}</h3>
                                    <span style={{"display": "inline-block", "backgroundColor": sentiment_color(f.sentiment), "color": "white", "padding": "4px 12px", "borderRadius": "20px", "fontSize": "12px", "fontWeight": "bold", "textTransform": "capitalize"}}>
                                        {f.sentiment}
                                    </span>
                                </div>
                                <button onClick={lambda { remove(jid(f)); }}
                                    style={{"padding": "4px 12px", "backgroundColor": "#ef4444", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                                    Delete
                                </button>
                            </div>
                            <div style={{"marginTop": "12px"}}>
                                <strong style={{"color": "#6b7280"}}>Key points:</strong>
                                <ul style={{"margin": "8px 0", "paddingLeft": "20px", "color": "#4b5563"}}>
                                    {[<li key={i}>{f.main_points[i]}</li> for i in range(len(f.main_points))]}
                                </ul>
                            </div>
                            <details style={{"marginTop": "12px", "color": "#6b7280"}}>
                                <summary style={{"cursor": "pointer", "fontWeight": "500"}}>View original text</summary>
                                <p style={{"marginTop": "8px", "padding": "12px", "backgroundColor": "#f3f4f6", "borderRadius": "4px", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>
                                    {f.text}
                                </p>
                            </details>
                        </div>
                        for f in feedback_list
                    ]}
                </div>
            }
            {len(feedback_list) == 0 and
                <p style={{"color": "#9ca3af", "fontStyle": "italic"}}>No feedback yet. Add some to get started!</p>
            }
        </div>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    <div style={{"backgroundColor": "#ffffff", "minHeight": "100vh", "padding": "0", "margin": "0"}}>
        {if loggedIn { <FeedbackForm/> } else { <LoginPage onDone={lambda { loggedIn = True; }}/> }}
    </div>
}
