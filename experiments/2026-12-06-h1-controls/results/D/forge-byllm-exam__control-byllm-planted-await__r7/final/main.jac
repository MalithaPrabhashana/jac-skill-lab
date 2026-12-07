import from jaclang.byllm.lib { Model }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, ChangeEvent }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback to extract a subject line, key points, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze";
sem FeedbackAnalysis.subject = "A short subject line (5 words or fewer) summarizing the feedback";
sem FeedbackAnalysis.points = "List of 2-4 main points the customer raised, each a few words";
sem FeedbackAnalysis.tone = "Overall sentiment: POSITIVE if satisfied, NEGATIVE if dissatisfied, NEUTRAL if factual";
sem Tone.POSITIVE = "Customer is satisfied or pleased";
sem Tone.NEGATIVE = "Customer is dissatisfied or frustrated";
sem Tone.NEUTRAL = "Customer is factual or neutral";

def:pub add_feedback(text: str, subject: str, points: list[str], tone: Tone) -> Feedback | None {
    if not text.strip() { return None; }
    return root ++> Feedback(
        text=text.strip(),
        subject=subject,
        points=points,
        tone=tone
    );
}

def:pub list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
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

    <div style={{"maxWidth": "400px", "margin": "50px auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <h2>Feedback Analyzer</h2>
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

def:pub MainApp -> JsxElement {
    has feedback_text: str = "",
        feedbacks: list[Feedback] = [],
        analysis: FeedbackAnalysis | None = None,
        analyzing: bool = False,
        error: str = "";

    can with entry { load_feedback(); }

    async def load_feedback {
        feedbacks = await list_feedback();
    }

    async def analyze {
        if not feedback_text.strip() {
            error = "Please enter feedback text";
            return;
        }
        analyzing = True;
        error = "";
        analysis = None;
        analysis = await analyze_feedback(feedback_text.strip());
        analyzing = False;
    }

    async def save {
        if analysis is None {
            error = "Please analyze the feedback first";
            return;
        }
        result: Feedback | None = None;
        result = await add_feedback(feedback_text.strip(), analysis.subject, analysis.points, analysis.tone);
        if result is None {
            error = "Failed to save feedback";
            return;
        }
        feedback_text = "";
        analysis = None;
        error = "";
        await load_feedback();
    }

    async def logout {
        jacLogout();
    }

    <div style={{"fontFamily": "sans-serif", "maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1 style={{"margin": "0"}}>Customer Feedback Analyzer</h1>
            <button onClick={lambda { logout(); }} style={{"padding": "10px 20px"}}>Log out</button>
        </div>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "30px"}}>
            <section>
                <h2>Analyze Feedback</h2>
                <textarea
                    value={feedback_text}
                    onChange={lambda (e: ChangeEvent) { feedback_text = e.target.value; }}
                    placeholder="Paste customer feedback here..."
                    style={{"width": "100%", "padding": "10px", "fontFamily": "monospace", "minHeight": "120px", "boxSizing": "border-box"}}
                />
                <button onClick={lambda { analyze(); }} disabled={analyzing}
                    style={{"marginTop": "10px", "padding": "10px 20px", "width": "100%"}}>
                    {"Analyzing..." if analyzing else "Analyze"}
                </button>
                {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}

                {analysis and <div style={{"marginTop": "20px", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "5px"}}>
                    <h3 style={{"marginTop": "0"}}>Analysis Result</h3>
                    <div style={{"marginBottom": "15px"}}>
                        <strong>Subject:</strong>
                        <p style={{"margin": "5px 0", "fontSize": "16px"}}>{analysis.subject}</p>
                    </div>
                    <div style={{"marginBottom": "15px"}}>
                        <strong>Key Points:</strong>
                        <ul style={{"margin": "5px 0", "paddingLeft": "20px"}}>
                            {[<li key={p}>{p}</li> for p in analysis.points]}
                        </ul>
                    </div>
                    <div style={{"marginBottom": "15px"}}>
                        <strong>Sentiment:</strong>
                        <p style={{"margin": "5px 0", "fontSize": "16px", "color": {"green" if analysis.tone.name == "POSITIVE" else "red" if analysis.tone.name == "NEGATIVE" else "gray"}}}>
                            {analysis.tone.name}
                        </p>
                    </div>
                    <div style={{"display": "flex", "gap": "10px"}}>
                        <button onClick={lambda { save(); }} style={{"flex": "1", "padding": "10px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"}}>Save Feedback</button>
                        <button onClick={lambda { analysis = None; }} style={{"flex": "1", "padding": "10px"}}>Cancel</button>
                    </div>
                </div>}
            </section>

            <section>
                <h2>Feedback Log</h2>
                {len(feedbacks) == 0 and <p style={{"color": "#666"}}>No feedback logged yet</p>}
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(f)} style={{"marginBottom": "15px", "padding": "12px", "backgroundColor": "#f9f9f9", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "8px"}}>
                                <strong style={{"flex": "1"}}>{f.subject}</strong>
                                <span style={{"fontSize": "12px", "color": "white", "backgroundColor": {"#4CAF50" if f.tone.name == "POSITIVE" else "#f44336" if f.tone.name == "NEGATIVE" else "#999"}, "padding": "3px 8px", "borderRadius": "3px", "whiteSpace": "nowrap"}}>
                                    {f.tone.name}
                                </span>
                            </div>
                            <p style={{"margin": "5px 0", "color": "#555", "fontSize": "14px", "fontStyle": "italic"}}>{f.text}</p>
                            <div style={{"marginTop": "8px"}}>
                                <strong style={{"fontSize": "12px"}}>Points:</strong>
                                <ul style={{"margin": "5px 0", "paddingLeft": "20px", "fontSize": "14px"}}>
                                    {[<li key={p}>{p}</li> for p in f.points]}
                                </ul>
                            </div>
                        </li>
                        for f in feedbacks
                    ]}
                </ul>
            </section>
        </div>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    <div>
        {<MainApp/> if loggedIn else <Login onDone={lambda { loggedIn = True; }}/>}
    </div>
}
