"""Login page: sign up or log in with a username and password."""

import from "@jac/runtime" { jacLogin, jacSignup, navigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        failed: bool = False;

    async def go(action: str) -> None;

    return
        <div>
            <h1>Linked notes</h1>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: any) { username = e.target.value; }}
            />
            <input
                type="password"
                placeholder="Password"
                value={password}
                onChange={lambda (e: any) { password = e.target.value; }}
            />
            <button onClick={lambda { go("login"); }}>Log in</button>
            <button onClick={lambda { go("signup"); }}>Sign up</button>
            {(<p>Login failed</p>) if failed else None}
        </div>;
}
