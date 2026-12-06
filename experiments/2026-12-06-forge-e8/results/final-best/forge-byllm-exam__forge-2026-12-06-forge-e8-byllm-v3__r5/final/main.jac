import from store { Feedback, add_feedback, list_feedback }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, ChangeEvent, FormEvent, SignupResult }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        feedbackList: list[Feedback] = [],
        feedbackText: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        if loggedIn {
            feedbackList = await list_feedback();
        }
    }

    async def addFeedback(e: FormEvent) {
        e.preventDefault();
        if not feedbackText.strip() {
            error = "Please enter feedback";
            return;
        }
        loading = True;
        error = "";
        made: Feedback | None = None;
        made = await add_feedback(feedbackText);
        loading = False;
        if made is None {
            error = "Could not analyze feedback";
            return;
        }
        feedbackText = "";
        await load();
    }

    def logout_user {
        jacLogout();
        loggedIn = False;
    }

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; load(); }} />;
    }

    <div>
        <h1>Bakery Feedback Analyzer</h1>
        <button onClick={lambda { logout_user(); }}>Log out</button>

        <form onSubmit={addFeedback}>
            <textarea placeholder="Paste customer feedback here..."
                value={feedbackText}
                onChange={lambda (e: ChangeEvent) { feedbackText = e.target.value; }}
                disabled={loading}
                rows={6}
            />
            <br/>
            <button type="submit" disabled={loading}>Analyze Feedback</button>
        </form>

        {error and <p>{error}</p>}

        <div>
            <h2>Feedback Log ({len(feedbackList)} total)</h2>
            {[
                <div>
                    <h3>{f.subject}</h3>
                    <p><strong>Tone:</strong> {f.tone}</p>
                    <p><strong>Key points:</strong></p>
                    <ul>
                        {[<li>{p}</li> for p in f.points]}
                    </ul>
                    <details>
                        <summary>Original feedback</summary>
                        <p>{f.text}</p>
                    </details>
                </div>
                for f in feedbackList
            ]}
            {len(feedbackList) == 0 and <p>No feedback yet.</p>}
        </div>
    </div>
}

def Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "",
        password: str = "",
        error: str = "";

    async def handle_login {
        if not username.strip() or not password.strip() {
            error = "Enter username and password";
            return;
        }
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def handle_signup {
        if not username.strip() or not password.strip() {
            error = "Enter username and password";
            return;
        }
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        error = "";
        await handle_login();
    }

    <div>
        <h2>Bakery Feedback Analyzer</h2>
        <p>Log in or create an account to get started</p>
        <input placeholder="Username" value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        <input placeholder="Password" type="password" value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        <button onClick={lambda { handle_login(); }}>Log In</button>
        <button onClick={lambda { handle_signup(); }}>Create Account</button>
        {error and <p>{error}</p>}
    </div>
}
