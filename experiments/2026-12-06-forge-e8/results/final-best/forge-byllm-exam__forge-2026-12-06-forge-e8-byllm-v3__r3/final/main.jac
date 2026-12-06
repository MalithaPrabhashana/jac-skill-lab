import from store { Feedback, add_feedback, list_feedback }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
        <h2>Feedback Log</h2>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "margin": "8px 0", "boxSizing": "border-box"}}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "margin": "8px 0", "boxSizing": "border-box"}}/>
        <button onClick={lambda { signUp(); }}
            style={{"width": "48%", "padding": "8px", "marginRight": "4px", "cursor": "pointer"}}>Sign up</button>
        <button onClick={lambda { logIn(); }}
            style={{"width": "48%", "padding": "8px", "cursor": "pointer"}}>Log in</button>
        {error and <p style={{"color": "#d32f2f", "marginTop": "8px"}}>{error}</p>}
    </div>
}

def:pub FeedbackForm(onSubmit: Callable[[str], None]) -> JsxElement {
    has feedback: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        if feedback.strip() {
            await onSubmit(feedback);
            feedback = "";
        }
    }

    <form onSubmit={submit} style={{"marginBottom": "20px"}}>
        <textarea placeholder="Paste customer feedback here..." value={feedback}
            onChange={lambda (e: ChangeEvent) { feedback = e.target.value; }}
            style={{"width": "100%", "height": "100px", "padding": "8px", "fontFamily": "monospace", "boxSizing": "border-box"}}/>
        <button type="submit" style={{"marginTop": "8px", "padding": "8px 16px", "cursor": "pointer"}}>Analyze</button>
    </form>
}

def:pub FeedbackItem(item: Feedback) -> JsxElement {
    tone_color = "positive" if item.tone == "positive" else ("negative" if item.tone == "negative" else "neutral");
    tone_bg = "#e8f5e9" if tone_color == "positive" else ("#ffebee" if tone_color == "negative" else "#f5f5f5");
    tone_text = "#1b5e20" if tone_color == "positive" else ("#b71c1c" if tone_color == "negative" else "#424242");

    <div style={{"border": "1px solid #ddd", "borderRadius": "4px", "padding": "12px", "marginBottom": "12px", "backgroundColor": tone_bg}}>
        <div style={{"marginBottom": "8px"}}>
            <strong>{item.subject}</strong>
            <span style={{"marginLeft": "12px", "padding": "2px 8px", "borderRadius": "3px", "backgroundColor": "white", "color": tone_text, "fontSize": "12px", "textTransform": "capitalize"}}>
                {item.tone}
            </span>
        </div>
        <ul style={{"margin": "8px 0", "paddingLeft": "20px"}}>
            {[<li key={point} style={{"marginBottom": "4px"}}>{point}</li> for point in item.bullets]}
        </ul>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        feedbacks: list[Feedback] = [],
        loading: bool = False,
        error: str = "";

    can with [loggedIn] entry {
        if loggedIn {
            load();
        }
    }

    async def load {
        feedbacks = await list_feedback();
    }

    async def handle_submit(text: str) {
        loading = True;
        error = "";
        result: Feedback | None = None;
        result = await add_feedback(text);
        if result is None {
            error = "Could not analyze feedback";
            loading = False;
            return;
        }
        await load();
        loading = False;
    }

    <div style={{"fontFamily": "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif", "padding": "20px", "maxWidth": "800px", "margin": "0 auto"}}>
        {not loggedIn and <Login onDone={lambda { loggedIn = True; load(); }}/>}
        {loggedIn and <div>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "20px"}}>
                <h1 style={{"margin": "0"}}>Feedback Log</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; }}
                    style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
            </div>
            <FeedbackForm onSubmit={handle_submit}/>
            {loading and <p style={{"color": "#666"}}>Analyzing...</p>}
            {error and <p style={{"color": "#d32f2f"}}>{error}</p>}
            {len(feedbacks) > 0 and <div>
                <h2>{len(feedbacks)} feedback{len(feedbacks) != 1 and "s" or ""}</h2>
                <div>
                    {[<FeedbackItem key={jid(f)} item={f}/> for f in feedbacks]}
                </div>
            </div>}
            {len(feedbacks) == 0 and not loading and <p style={{"color": "#999"}}>No feedback yet.</p>}
        </div>}
    </div>
}
