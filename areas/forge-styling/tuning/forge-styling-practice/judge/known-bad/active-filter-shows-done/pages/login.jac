import from "@jac/runtime" { useNavigate, jacLogin, jacSignup, SignupResult }
import from components.ui.card { Card, CardHeader, CardTitle, CardDescription, CardContent }
import from components.ui.input { Input }
import from components.ui.label { Label }
import from components.ui.button { Button }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        error: str = "";

    nav = useNavigate();

    async def log_in {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/tasks");
    }

    async def sign_up {
        made: SignupResult | None = None;
        ok: bool = False;
        made = await jacSignup(username, password);
        if not made.success {
            error = "Sign up failed";
            return;
        }
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        nav("/tasks");
    }

    <div className="auth-wrap">
        <Card className="auth-card">
            <CardHeader>
                <CardTitle>Sign in</CardTitle>
                <CardDescription>Enter a username to access your tasks.</CardDescription>
            </CardHeader>
            <CardContent>
                <form className="form" onSubmit={lambda (e: FormEvent) { e.preventDefault(); log_in(); }}>
                    <div className="field">
                        <Label htmlFor="username">Username</Label>
                        <Input
                            id="username"
                            value={username}
                            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                        />
                    </div>
                    <div className="field">
                        <Label htmlFor="password">Password</Label>
                        <Input
                            id="password"
                            type="password"
                            value={password}
                            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                        />
                    </div>
                    {<p className="error-text">{error}</p> if error else None}
                    <Button type="submit" className="btn-full">Log in</Button>
                    <Button type="button" variant="outline" className="btn-full" onClick={lambda { sign_up(); }}>
                        Sign up
                    </Button>
                </form>
            </CardContent>
        </Card>
    </div>
}
