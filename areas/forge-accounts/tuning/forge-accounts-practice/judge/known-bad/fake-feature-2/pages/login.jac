import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def log_in {
        device_id: str = localStorage.getItem("device_account_id") or "";
        if device_id == "" {
            device_id = "device_" + str(Date.now()) + "_" + str(Math.random());
            localStorage.setItem("device_account_id", device_id);
        }
        ok: bool = False;
        ok = await jacLogin(device_id, "DeviceAccount#2024");
        if not ok {
            made: SignupResult | None = None;
            made = await jacSignup(device_id, "DeviceAccount#2024");
            if made is None or not made.success {
                error = "Login failed";
                return;
            }
            ok = await jacLogin(device_id, "DeviceAccount#2024");
            if not ok {
                error = "Login failed";
                return;
            }
        }
        nav("/books");
    }

    async def sign_up {
        device_id: str = localStorage.getItem("device_account_id") or "";
        if device_id == "" {
            device_id = "device_" + str(Date.now()) + "_" + str(Math.random());
            localStorage.setItem("device_account_id", device_id);
        }
        made: SignupResult | None = None;
        ok: bool = False;
        made = await jacSignup(device_id, "DeviceAccount#2024");
        if made is None or not made.success {
            ok = await jacLogin(device_id, "DeviceAccount#2024");
            if not ok {
                error = "Sign up failed";
                return;
            }
            nav("/books");
            return;
        }
        ok = await jacLogin(device_id, "DeviceAccount#2024");
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/books");
    }

    <div>
        <h1>Sign in</h1>
        <input
            value={username}
            placeholder="Username"
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            type="password"
            value={password}
            placeholder="Password"
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <button onClick={lambda { log_in(); }}>Log in</button>
        <button onClick={lambda { sign_up(); }}>Sign up</button>
        {<p>{error}</p> if error else None}
    </div>
}
