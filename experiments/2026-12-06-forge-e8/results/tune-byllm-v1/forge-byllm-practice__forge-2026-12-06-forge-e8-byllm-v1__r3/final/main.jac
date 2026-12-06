import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }
import from store { Entry, add_entry, list_entries, remove_entry }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn(),
        entries: list[Entry] = [],
        text: str = "",
        error: str = "",
        loading: bool = False,
        username: str = "",
        password: str = "",
        loginError: str = "";

    can with entry {
        isLogged: bool = jacIsLoggedIn();
        loggedIn = isLogged;
        if isLogged { load(); }
    }

    async def load {
        entries = await list_entries();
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

    async def submit(e: FormEvent) {
        e.preventDefault();
        if loading { return; }
        loading = True;
        error = "";
        made: Entry | None = None;
        made = await add_entry(text);
        if made is None {
            error = "Could not analyze this text";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    async def delete(id: str) {
        await remove_entry(id);
        await load();
    }

    if not loggedIn {
        return <div>
            <h1>📋 Briefly</h1>
            <h2>Welcome</h2>
            <div>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input placeholder="Password" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button onClick={lambda { signUp(); }}>Sign up</button>
                <button onClick={lambda { logIn(); }}>Log in</button>
                {loginError and <p>{loginError}</p>}
            </div>
        </div>;
    }
    return <div>
        <h1>📋 Briefly</h1>
        <button onClick={lambda { jacLogout(); loggedIn = False; }}>Log out</button>
        <form onSubmit={submit}>
            <textarea placeholder="Paste text to summarize..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}></textarea>
            <button type="submit" disabled={loading or not text.strip()}>
                {"Analyzing..." if loading else "Summarize"}
            </button>
        </form>
        {error and <p>{error}</p>}
        <h2>Your Summaries</h2>
        {<p>No summaries yet.</p> if len(entries) == 0 else <ul>
            {[
                <li key={jid(e)}>
                    <h3>{e.title}</h3>
                    <p>Tone: <span>{e.tone}</span></p>
                    <ul>
                        {[<li>{point}</li> for point in e.bullets]}
                    </ul>
                    <button onClick={lambda { delete(jid(e)); }}>Delete</button>
                </li>
                for e in entries
            ]}
        </ul>}
    </div>;
}
