import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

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
    import time;
    subject: str = "Feedback from customer";
    main_points: list[str] = ["Customer submitted feedback"];
    sentiment: Sentiment = Sentiment.NEUTRAL;
    return root ++> Feedback(
        text=text.strip(),
        subject=subject,
        main_points=main_points,
        sentiment=sentiment,
        created_at=int(time.time())
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];

    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

def:protect list_feedback -> list[Feedback] {
    res = root spawn ListFeedback();
    return sorted(res.reports, key=lambda (f: Feedback) -> int { return -f.created_at; });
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

    <div class="login-container">
        <h2>Feedback Logger</h2>
        <div class="login-form">
            <input placeholder="Username" value={username}
                onChange={lambda (e: any) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: any) { password = e.target.value; }}/>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
        </div>
        {error and <p class="error">{error}</p>}
    </div>
}

def sentiment_color(s: Sentiment) -> str {
    if s == Sentiment.POSITIVE { return "#4CAF50"; }
    elif s == Sentiment.NEGATIVE { return "#f44336"; }
    return "#2196F3";
}

def button_text(processing: bool) -> str {
    if processing { return "Processing..."; }
    return "Analyze Feedback";
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        feedback_list: list[Feedback] = [],
        text: str = "",
        processing: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        feedback_list = await list_feedback();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        processing = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(text);
        processing = False;
        if made is None {
            error = "Failed to process feedback";
            return;
        }
        text = "";
        await load();
    }

    async def logout {
        jacLogout();
        loggedIn = False;
    }

    <div class="app">
        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; background: #f5f5f5; }
            .app { max-width: 600px; margin: 20px auto; padding: 20px; }
            .login-container { background: white; padding: 30px; border-radius: 8px; text-align: center; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .login-form { display: flex; flex-direction: column; gap: 10px; margin: 20px 0; }
            .login-form input { padding: 10px; font-size: 14px; border: 1px solid #ddd; border-radius: 4px; }
            .login-form button { padding: 10px; font-size: 14px; background: #2196F3; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .login-form button:hover { background: #1976D2; }
            .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
            .header h1 { font-size: 24px; }
            .header button { background: #f44336; color: white; border: none; padding: 8px 16px; border-radius: 4px; cursor: pointer; }
            .form-box { background: white; padding: 20px; border-radius: 8px; margin-bottom: 20px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .form-box form { display: flex; flex-direction: column; gap: 10px; }
            .form-box textarea { padding: 10px; font-size: 14px; border: 1px solid #ddd; border-radius: 4px; font-family: inherit; min-height: 100px; }
            .form-box button { padding: 10px; font-size: 14px; background: #2196F3; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .form-box button:hover:not(:disabled) { background: #1976D2; }
            .form-box button:disabled { background: #ccc; cursor: not-allowed; }
            .error { color: #f44336; padding: 10px; background: #ffebee; border-radius: 4px; }
            .feedback-item { background: white; padding: 15px; border-radius: 8px; margin-bottom: 10px; border-left: 4px solid; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .feedback-subject { font-weight: bold; margin-bottom: 8px; }
            .feedback-sentiment { font-size: 12px; padding: 4px 8px; border-radius: 3px; color: white; display: inline-block; margin-bottom: 8px; }
            .feedback-points { margin: 10px 0; }
            .feedback-points li { margin-left: 20px; margin-top: 4px; }
            .feedback-text { font-size: 13px; color: #666; margin-top: 10px; padding: 10px; background: #f9f9f9; border-radius: 3px; }
            .feedback-list { margin-top: 20px; }
            .feedback-list h2 { font-size: 18px; margin-bottom: 15px; }
            .empty { text-align: center; color: #999; padding: 20px; }
        """}</style>

        {<div>
            <div class="header">
                <h1>Feedback Logger</h1>
                <button onClick={lambda { logout(); }}>Log out</button>
            </div>

            <div class="form-box">
                <form onSubmit={add}>
                    <textarea
                        placeholder="Paste customer feedback here..."
                        value={text}
                        onChange={lambda (e: any) { text = e.target.value; }}
                        disabled={processing}
                    />
                    <button type="submit" disabled={processing}>
                        {button_text(processing)}
                    </button>
                </form>
                {error and <p class="error">{error}</p>}
            </div>

            <div class="feedback-list">
                <h2>Feedback Log ({len(feedback_list)})</h2>
                {len(feedback_list) == 0 and <p class="empty">No feedback logged yet. Add your first piece of feedback above.</p>}
                {len(feedback_list) > 0 and <div>
                    {[
                        <div key={jid(f)} class="feedback-item" style={{"border-left-color": sentiment_color(f.sentiment)}}>
                            <div class="feedback-subject">{f.subject}</div>
                            <div class="feedback-sentiment" style={{"background": sentiment_color(f.sentiment)}}>
                                {f.sentiment}
                            </div>
                            <div class="feedback-points">
                                <strong>Main points:</strong>
                                <ul>
                                    {[<li key={i}>{p}</li> for (i, p) in enumerate(f.main_points)]}
                                </ul>
                            </div>
                            <div class="feedback-text">{f.text}</div>
                        </div>
                        for f in feedback_list
                    ]}
                </div>}
            </div>
        </div> if loggedIn else <Login onDone={lambda { loggedIn = True; load(); }} />}
    </div>
}
