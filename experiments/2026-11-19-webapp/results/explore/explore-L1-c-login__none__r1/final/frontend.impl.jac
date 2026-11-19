"""Implementations for the login frontend component."""

impl app.loadVisits -> None {
    result = root spawn GetVisits();
    visits = result.reports[0].count if result.reports else 0;
}

impl app.handleSignup -> None {
    error = "";
    if not username.strip() or not password {
        return;
    }
    result = await jacSignup(username, password);
    if not result.success {
        error = result.error if result.error else "Sign up failed";
        return;
    }
    # jacSignup only creates the account; it does not establish a session,
    # so log the new account in to actually get a token.
    success = await jacLogin(username, password);
    if success {
        isLoggedIn = True;
        username = "";
        password = "";
        loadVisits();
    } else {
        error = "Login failed";
    }
}

impl app.handleLogin -> None {
    error = "";
    if not username.strip() or not password {
        return;
    }
    success = await jacLogin(username, password);
    if success {
        isLoggedIn = True;
        username = "";
        password = "";
        loadVisits();
    } else {
        error = "Login failed";
    }
}

impl app.handleLogout -> None {
    jacLogout();
    isLoggedIn = False;
    visits = 0;
    username = "";
    password = "";
    error = "";
}

impl app.handleVisit -> None {
    result = root spawn IncrementVisits();
    if result.reports {
        visits = result.reports[0].count;
    }
}
