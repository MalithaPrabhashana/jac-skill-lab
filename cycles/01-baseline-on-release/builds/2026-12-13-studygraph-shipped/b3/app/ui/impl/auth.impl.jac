impl AuthScreen(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has joining: bool = False;
    has username: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        busy = True;
        problem = "";
        given = {"username": username.strip(), "password": password, "email": ""};
        try {
            asks: any = await sign_in_asks();
            wanted = "register" if joining else "login";
            action = [a for a in asks.actions if a.name == wanted][0];
            await sign_in_with(action, {n: given[n] for n in action.needs if n in given});
            await onDone();
        } except RemoteError as err {
            problem = said(err);
        }
        busy = False;
    }

    return <main className="auth">
        <div className="auth-pitch">
            <p className="brand"><Logo />StudyGraph</p>
            <h1>Your lecture notes, as a map of what you know.</h1>
            <p
            >Upload notes or a photo of the whiteboard. StudyGraph links the concepts, quizzes you on the weak ones, and answers questions from your own notes.</p>
            <Sketch />
        </div>
        <form className="card auth-form" onSubmit={submit}>
            <h2>{"Create your account" if joining else "Log in"}</h2>
            <label>Username<input
                    name="username"
                    autoComplete="username"
                    autoCapitalize="none"
                    required
                    minLength={3}
                    value={username}
                    onInput={lambda (e: any) { username = e.target.value; }}
                /></label>
            <label>Password<input
                    name="password"
                    type="password"
                    required
                    minLength={8}
                    value={password}
                    autoComplete={"new-password" if joining else "current-password"}
                    onInput={lambda (e: any) { password = e.target.value; }}
                /></label>
            {<p className="hint">At least 8 characters.</p> if joining else None}
            {<Problem text={problem} /> if problem else None}
            <button className="button" type="submit" disabled={busy}>
                {"One moment…" if busy else ("Sign up" if joining else "Log in")}
            </button>
            <p className="hint">
                {"Already have an account? " if joining else "New here? "}
                <button
                    type="button"
                    className="link"
                    onClick={lambda {
                        joining = not joining;
                        problem = "";
                    }}
                >{"Log in" if joining else "Sign up"}</button>
            </p>
        </form>
    </main>;
}

impl Logo -> JsxElement {
    return <svg className="logo" viewBox="0 0 32 32" aria-hidden="true">
        <path d="M8 23 16 8l9 12" />
        <circle className="strong" cx="8" cy="23" r="5" />
        <circle className="learning" cx="16" cy="8" r="5" />
        <circle className="weak" cx="25" cy="20" r="5" />
    </svg>;
}

impl Sketch -> JsxElement {
    return <svg
        className="sketch"
        viewBox="0 0 420 210"
        role="img"
        aria-label="A small concept map: photosynthesis linked to the Calvin cycle, light reactions and ATP"
    >
        <path d="M110 60 250 40M110 60 170 150M250 40 330 130M170 150 330 130" />
        {[
            <g key={name} transform={f"translate({x} {y})"} className={tone}>
                <circle r="15" />
                <text y="34">{name}</text>
            </g>
            for (name, x, y, tone) in [
                ("Photosynthesis", 110, 60, "strong"),
                ("Light reactions", 250, 40, "learning"),
                ("Calvin cycle", 170, 150, "weak"),
                ("ATP", 330, 130, "strong"),
            ]
        ]}
    </svg>;
}
