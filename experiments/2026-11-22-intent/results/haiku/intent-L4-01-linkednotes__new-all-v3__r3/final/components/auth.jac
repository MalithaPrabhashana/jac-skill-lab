import from store { login, signup }

def:pub LoginSignup -> JsxElement {
    has mode: str = "login",
        username: str = "",
        password: str = "",
        error: str = "",
        loading: bool = False;

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        loading = True;
        error = "";
        success = await login(username, password);
        loading = False;
        if not success {
            error = "Invalid username or password";
            return;
        }
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        loading = True;
        error = "";
        success = await signup(username, password);
        loading = False;
        if not success {
            error = "Username taken or invalid input";
            return;
        }
        success = await login(username, password);
        loading = False;
        if not success {
            error = "Signup succeeded but login failed";
            return;
        }
    }

    <div class="auth-container">
        <h1>LinkedNotes</h1>
        {mode == "login" and <form onSubmit={handle_login}>
            <h2>Login</h2>
            <input
                type="text"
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
            <button type="submit" disabled={loading}>Login</button>
            <button type="button" onClick={lambda { mode = "signup"; error = ""; }}>Sign Up</button>
            {error and <p class="error">{error}</p>}
        </form>}
        {mode == "signup" and <form onSubmit={handle_signup}>
            <h2>Sign Up</h2>
            <input
                type="text"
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
            <button type="submit" disabled={loading}>Sign Up</button>
            <button type="button" onClick={lambda { mode = "login"; error = ""; }}>Back to Login</button>
            {error and <p class="error">{error}</p>}
        </form>}
    </div>
}
