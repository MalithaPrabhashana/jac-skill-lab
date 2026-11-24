"""Linked notes - login / signup page."""

import from "@jac/runtime" { jacLogin, jacSignup, useNavigate, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def doLogin {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    async def doSignup {
        result: SignupResult | None = None;
        ok: bool = False;
        result = await jacSignup(username, password);
        if not result.success {
            error = "Login failed";
            return;
        }
        ok = await jacLogin(username, password);
        if ok {
            nav("/notes");
        } else {
            error = "Login failed";
        }
    }

    <div style={{"maxWidth": "320px", "margin": "4rem auto", "fontFamily": "system-ui"}}>
        <h1>Linked Notes</h1>
        <input
            type="text"
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
            style={{"display": "block", "width": "100%", "marginBottom": "0.5rem", "padding": "0.5rem"}}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
            style={{"display": "block", "width": "100%", "marginBottom": "0.5rem", "padding": "0.5rem"}}
        />
        <div style={{"display": "flex", "gap": "0.5rem"}}>
            <button onClick={doLogin}>Log in</button>
            <button onClick={doSignup}>Sign up</button>
        </div>
        {error and <p style={{"color": "red"}}>{error}</p>}
    </div>
}
