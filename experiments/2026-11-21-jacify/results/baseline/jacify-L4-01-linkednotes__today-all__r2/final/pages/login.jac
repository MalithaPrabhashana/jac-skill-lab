"""Sign up or log in."""

import from "@jac/runtime" { SignupResult, jacLogin, jacSignup, useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    nav = useNavigate();

    async def doLogin -> None;
    async def doSignup -> None;

    <div>
        <h1>Linked notes</h1>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <button onClick={doLogin}>Log in</button>
        <button onClick={doSignup}>Sign up</button>
        {if failed { <p>Login failed</p> }}
    </div>
}
