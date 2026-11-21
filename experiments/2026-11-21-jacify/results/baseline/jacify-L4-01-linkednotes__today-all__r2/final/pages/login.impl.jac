impl LoginPage.doLogin -> None {
    ok: bool = False;
    ok = await jacLogin(username, password);
    if ok {
        nav("/notes");
    } else {
        failed = True;
    }
}

impl LoginPage.doSignup -> None {
    result: SignupResult | None = None;
    login_ok: bool = False;

    result = await jacSignup(username, password);
    if not result.success {
        failed = True;
        return;
    }
    login_ok = await jacLogin(username, password);
    if login_ok {
        nav("/notes");
    } else {
        failed = True;
    }
}
