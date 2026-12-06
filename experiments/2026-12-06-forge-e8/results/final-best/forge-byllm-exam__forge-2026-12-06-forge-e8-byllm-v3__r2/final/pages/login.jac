def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "",
        isSignup: bool = False;

    async def logIn {
        req_str = "{\"identity\":{\"type\":\"username\",\"value\":\"" + username + "\"},\"credential\":{\"type\":\"password\",\"password\":\"" + password + "\"}}";
        resp = await fetch("/user/login", {
            method: "POST",
            headers: {"Content-Type": "application/json"},
            body: req_str
        });
        if resp.ok {
            window.location.href = "/";
        } else {
            error = "Login failed";
        }
    }

    async def signUp {
        req_str = "{\"identities\":[{\"type\":\"username\",\"value\":\"" + username + "\"}],\"credential\":{\"type\":\"password\",\"password\":\"" + password + "\"}}";
        resp = await fetch("/user/register", {
            method: "POST",
            headers: {"Content-Type": "application/json"},
            body: req_str
        });
        if resp.ok {
            await logIn();
        } else {
            error = "Sign up failed";
        }
    }

    <div class="login-page">
        <h1>Feedback Log</h1>
        <div class="login-form">
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
            {isSignup and
                <button onClick={lambda { signUp(); }}>Create Account</button>
            }
            {not isSignup and
                <button onClick={lambda { logIn(); }}>Log In</button>
            }
            {error and <p class="error">{error}</p>}
            {isSignup and
                <p><button type="button" onClick={lambda { isSignup = False; error = ""; }}>Back to login</button></p>
            }
            {not isSignup and
                <p><button type="button" onClick={lambda { isSignup = True; error = ""; username = ""; password = ""; }}>Create account</button></p>
            }
        </div>
    </div>
}
