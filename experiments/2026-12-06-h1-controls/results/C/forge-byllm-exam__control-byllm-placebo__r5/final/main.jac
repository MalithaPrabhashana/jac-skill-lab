import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }

enum:pub Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj:pub FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node:pub Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has created_at: int;
}

def:pub analyze_feedback(text: str) -> FeedbackAnalysis {
    # TODO: Call LLM API for real analysis
    # For now, return a simple mock
    words: list[str] = text.strip().split();
    subject: str = " ".join(words[0:min(5, len(words))]);

    points: list[str] = [
        "Customer mentioned: " + (words[0] if len(words) > 0 else "feedback"),
        "Overall tone: " + ("Positive" if "great" in text or "love" in text or "excellent" in text else "Negative" if "poor" in text or "bad" in text or "hate" in text else "Neutral")
    ];

    sentiment: Sentiment = Sentiment.POSITIVE if "great" in text or "love" in text or "excellent" in text else Sentiment.NEGATIVE if "poor" in text or "bad" in text or "hate" in text else Sentiment.NEUTRAL;

    return FeedbackAnalysis(subject=subject, points=points, sentiment=sentiment);
}

def:pub add_feedback(text: str, subject: str, points: list[str], sentiment: Sentiment, created_at: int) -> Feedback | None {
    if not text.strip() { return None; }

    return root ++> Feedback(
        text=text.strip(),
        subject=subject,
        points=points,
        sentiment=sentiment,
        created_at=created_at
    );
}

def:pub list_feedback -> list[Feedback] {
    items: list[Feedback] = [root -->][?:Feedback];
    return sorted(items, key=lambda (f: Feedback) -> int {
        return -f.created_at;
    });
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
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px"}}>
        <h1>Feedback Log</h1>
        <p>Sign up or log in to track customer feedback.</p>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}/>
        <div style={{"display": "flex", "gap": "10px"}}>
            <button onClick={lambda { signUp(); }} style={{"flex": "1", "padding": "10px"}}>Sign up</button>
            <button onClick={lambda { logIn(); }} style={{"flex": "1", "padding": "10px"}}>Log in</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}

def FeedbackItem(f: Feedback) -> JsxElement {
    sentimentColor: str = "";
    sentimentBgColor: str = "";
    if f.sentiment == Sentiment.POSITIVE {
        sentimentColor = "#155724";
        sentimentBgColor = "#d4edda";
    } elif f.sentiment == Sentiment.NEGATIVE {
        sentimentColor = "#721c24";
        sentimentBgColor = "#f8d7da";
    } else {
        sentimentColor = "#383d41";
        sentimentBgColor = "#e2e3e5";
    }

    <li style={{"backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "marginBottom": "10px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "flex-start"}}>
            <div style={{"flex": "1"}}>
                <h3 style={{"margin": "0 0 8px 0"}}>{f.subject}</h3>
                <div style={{"display": "flex", "gap": "15px", "marginBottom": "10px"}}>
                    <span style={{"padding": "4px 10px", "borderRadius": "4px", "fontSize": "12px", "fontWeight": "bold", "backgroundColor": sentimentBgColor, "color": sentimentColor}}>
                        {str(f.sentiment)}
                    </span>
                </div>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "10px", "borderRadius": "4px", "marginBottom": "10px"}}>
                    <strong>Main points:</strong>
                    <ul style={{"margin": "5px 0 0 20px", "padding": "0"}}>
                        {[<li key={point}>{point}</li> for point in f.points]}
                    </ul>
                </div>
                <details style={{"cursor": "pointer"}}>
                    <summary style={{"color": "#007bff", "cursor": "pointer"}}>See original message</summary>
                    <pre style={{"backgroundColor": "#f5f5f5", "padding": "10px", "borderRadius": "4px", "overflow": "auto", "marginTop": "10px", "fontSize": "12px", "whiteSpace": "pre-wrap"}}>
                        {f.text}
                    </pre>
                </details>
            </div>
        </div>
    </li>
}

def:pub App -> JsxElement {
    has feedback: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        feedback = await list_feedback();
    }

    async def addFeedback(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }

        loading = True;
        error = "";

        try {
            analysis = await analyze_feedback(text);
            if analysis is None {
                error = "Could not analyze feedback. Try again.";
                loading = False;
                return;
            }

            timestamp: int = int(Date.now() / 1000);
            result = await add_feedback(text, analysis.subject, analysis.points, analysis.sentiment, timestamp);
            if result is None {
                error = "Could not save feedback";
                loading = False;
                return;
            }

            text = "";
            await load();
        } except Exception as e {
            error = "Error: " + str(e);
        }

        loading = False;
    }

    async def logOut {
        jacLogout();
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>Customer Feedback Log</h1>
            <button onClick={lambda { logOut(); }} style={{"padding": "10px 20px"}}>Log out</button>
        </div>

        <div style={{"backgroundColor": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <label style={{"display": "block", "marginBottom": "10px", "fontWeight": "bold"}}>
                Paste customer feedback:
            </label>
            <form onSubmit={addFeedback}>
                <textarea value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    placeholder="Paste email or message here..."
                    style={{"width": "100%", "padding": "10px", "minHeight": "100px", "marginBottom": "10px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                <button type="submit" disabled={loading}>
                    {<span>Analyzing...</span> if loading else <span>Add to log</span>}
                </button>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div>
            {len(feedback) == 0 and <p style={{"textAlign": "center", "color": "#666"}}>No feedback yet. Paste the first message above to get started.</p>}
            {len(feedback) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                {[<FeedbackItem f={f} key={jid(f)}/> for f in feedback]}
            </ul>}
        </div>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    <div>
        {<App/> if loggedIn else <Login onDone={lambda { loggedIn = True; }}/>}
    </div>
}
