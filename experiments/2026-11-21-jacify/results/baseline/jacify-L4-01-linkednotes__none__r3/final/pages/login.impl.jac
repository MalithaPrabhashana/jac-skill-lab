"""Implementation for the login page."""

impl LoginPage.go(action: str) -> None {
    ok: bool = False;
    if action == "login" {
        ok = await jacLogin(username, password);
    } else {
        result = await jacSignup(username, password);
        ok = result.success;
    }
    if ok {
        navigate("/notes");
    } else {
        failed = True;
    }
}
