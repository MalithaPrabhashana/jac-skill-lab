import from store { SummaryNode, add_summary, list_summaries, remove_summary }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        username: str = "",
        password: str = "",
        loginError: str = "",
        text: str = "",
        summaries: list[SummaryNode] = [],
        loading: bool = False,
        error: str = "";

    can with entry { load(); }

    async def load {
        if loggedIn {
            sums: list[SummaryNode] = [];
            sums = await list_summaries();
            summaries = sums;
        }
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            loginError = "Sign up failed";
            return;
        }
        await logIn();
    }

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            loginError = "Login failed";
            return;
        }
        loggedIn = True;
        username = "";
        password = "";
        loginError = "";
        await load();
    }

    async def summarize {
        if not text.strip() {
            error = "Please enter text to summarize";
            return;
        }
        loading = True;
        error = "";
        result: SummaryNode | None = None;
        result = await add_summary(text);
        loading = False;
        if result is None {
            error = "Failed to summarize text";
            return;
        }
        text = "";
        await load();
    }

    async def remove(id: str) {
        await remove_summary(id);
        await load();
    }

    if not loggedIn {
        return <div>
            <h1>Text Summarizer</h1>
            <form>
                <div>
                    <input placeholder="Username" value={username}
                        onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                </div>
                <div>
                    <input placeholder="Password" type="password" value={password}
                        onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                </div>
                <div>
                    <button type="button" onClick={lambda { signUp(); }}>Sign up</button>
                    <button type="button" onClick={lambda { logIn(); }}>Log in</button>
                </div>
            </form>
            {loginError and <p>{loginError}</p>}
        </div>;
    }

    return <div>
        <div>
            <h1>Text Summarizer</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; summaries = []; }}>Log out</button>
        </div>

        <div>
            <textarea placeholder="Paste your text here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button onClick={lambda { summarize(); }} disabled={loading}>Summarize</button>
        </div>
        {error and <p>{error}</p>}

        <h2>Your Summaries ({len(summaries)})</h2>
        <ul>
            {[
                <li key={jid(s)}>
                    <h3>{s.title}</h3>
                    <p><strong>Sentiment:</strong> {s.sentiment}</p>
                    <div>
                        <strong>Key Points:</strong>
                        <ul>
                            {[<li>{p}</li> for p in s.key_points]}
                        </ul>
                    </div>
                    <button onClick={lambda { remove(jid(s)); }}>Delete</button>
                </li>
                for s in summaries
            ]}
        </ul>
    </div>;
}
