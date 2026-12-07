import from store { Feedback, add_feedback, list_feedback }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult, ChangeEvent }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        feedback_list: list[Feedback] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        if loggedIn {
            feedback_list = await list_feedback();
        }
    }

    async def submit_feedback {
        if not text.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        await add_feedback(text);
        text = "";
        await load();
        loading = False;
    }

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; load(); }} />;
    }

    <div>
        <h1>Feedback Analyzer</h1>
        <button onClick={lambda { jacLogout(); loggedIn = False; }}>Log out</button>

        <h2>Add Feedback</h2>
        <textarea value={text}
            onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            placeholder="Paste customer feedback here..."
            rows={5}
            cols={60}
            disabled={loading}/>
        <br/>
        <button onClick={lambda { submit_feedback(); }} disabled={loading}>
            {"Analyzing..." if loading else "Analyze"}
        </button>
        {error and <p>{error}</p>}

        <h2>Feedback Log</h2>
        {len(feedback_list) == 0 and <p>No feedback yet.</p>}
        {len(feedback_list) > 0 and
            <ul>
                {[
                    <li key={jid(fb)}>
                        <strong>{fb.subject}</strong> ({fb.sentiment})
                        <ul>
                            {[<li key={p}>{p}</li> for p in fb.points]}
                        </ul>
                    </li>
                    for fb in feedback_list
                ]}
            </ul>
        }
    </div>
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

    <div>
        <h1>Feedback Analyzer</h1>
        <h2>Log In or Sign Up</h2>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <br/>
        <input placeholder="Password (8+ chars)" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <br/>
        <button onClick={lambda { signUp(); }}>Sign up</button>
        <button onClick={lambda { logIn(); }}>Log in</button>
        {error and <p>{error}</p>}
    </div>
}
