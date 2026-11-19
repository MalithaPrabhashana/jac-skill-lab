"""Implementations for the login frontend component."""

impl app.loadVisits -> None {
    v: int = 0;
    v = await get_visits();
    visits = v;
}

impl app.handleSignup -> None {
    signup_result: SignupResult | None = None;
    login_ok: bool = False;

    error = "";
    if not username.strip() or not password.strip() {
        error = "Login failed";
        return;
    }

    signup_result = await jacSignup(username, password);
    if not signup_result.success {
        error = signup_result.error if signup_result.error else "Login failed";
        return;
    }

    login_ok = await jacLogin(username, password);
    if not login_ok {
        error = "Login failed";
        return;
    }

    username = "";
    password = "";
    loggedIn = True;
    await loadVisits();
}

impl app.handleLogin -> None {
    ok: bool = False;

    error = "";
    if not username.strip() or not password.strip() {
        error = "Login failed";
        return;
    }

    ok = await jacLogin(username, password);
    if not ok {
        error = "Login failed";
        return;
    }

    username = "";
    password = "";
    loggedIn = True;
    await loadVisits();
}

impl app.handleLogout -> None {
    jacLogout();
    loggedIn = False;
    username = "";
    password = "";
    error = "";
    visits = 0;
}

impl app.handleVisit -> None {
    v: int = 0;
    v = await add_visit();
    visits = v;
}
