impl AuthScreen(onDone: any) -> JsxElement {
    has mode: str = "login";
    has username: str = "";
    has email: str = "";
    has password: str = "";
    has busy: bool = False;
    has problem: str = "";

    async def submit(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        problem = "";
        user = username.strip().lower();
        if user == "" or password == "" {
            problem = "Enter your username and password.";
            return;
        }
        if mode == "register" and len(password) < 8 {
            problem = "Use a password of at least 8 characters.";
            return;
        }
        busy = True;
        try {
            asks: any = await sign_in_asks();
            if asks is None {
                await onDone();
                return;
            }
            chosen: any = None;
            for a in asks.actions {
                if a.name == mode {
                    chosen = a;
                }
            }
            if chosen is None {
                problem = "Signing in is not available right now.";
                busy = False;
                return;
            }
            given: dict[str, str] = {"username": user, "password": password};
            if mode == "register" and email.strip() != "" {
                given = {"username": user, "password": password, "email": email.strip()};
            }
            await sign_in_with(chosen, given);
            busy = False;
            await onDone();
        } except RemoteError as err {
            problem = str(err.detail);
            busy = False;
        } except Exception as err {
            problem = "Could not reach StudyGraph. Check your connection and try again.";
            busy = False;
        }
    }

    return <div className="auth-wrap">
        <section className="auth-hero">
            <div className="row">
                <div className="brand-mark"><Icon name="graph" size={20} /></div>
                <strong style={{"fontSize": "20px"}}>StudyGraph</strong>
            </div>
            <h1>Turn your lecture notes into a map you can master.</h1>
            <p
            >Upload notes, PDFs or photos of the whiteboard. StudyGraph pulls out the key concepts, links them into a knowledge graph, and quizzes you on your weak spots.</p>
            <div className="hero-points">
                <div className="hero-point"><span className="hp-icon">
                        <Icon name="graph" />
                    </span>An interactive concept map for every course</div>
                <div className="hero-point"><span className="hp-icon">
                        <Icon name="quiz" />
                    </span>Spaced-repetition quizzes, weakest concepts first</div>
                <div className="hero-point"><span className="hp-icon">
                        <Icon name="chat" />
                    </span>A tutor that only answers from your own notes</div>
            </div>
        </section>
        <section className="auth-panel">
            <form className="auth-card card" onSubmit={submit}>
                <h2>{"Welcome back" if mode == "login" else "Create your account"}</h2>
                <p className="muted small" style={{"margin": "0"}}>
                    {"Sign in to continue studying."
                        if mode == "login"
                        else "It takes ten seconds. Your notes stay private to you."}
                </p>
                <div className="segmented" role="tablist">
                    <button
                        type="button"
                        className={"on" if mode == "login" else ""}
                        onClick={lambda {
                            mode = "login";
                            problem = "";
                        }}
                    >Log in</button>
                    <button
                        type="button"
                        className={"on" if mode == "register" else ""}
                        onClick={lambda {
                            mode = "register";
                            problem = "";
                        }}
                    >Sign up</button>
                </div>
                <div className="field">
                    <label htmlFor="username">Username</label>
                    <input
                        id="username"
                        className="input"
                        autoComplete="username"
                        value={username}
                        placeholder="e.g. sam_lee"
                        onInput={lambda (e: any) { username = e.target.value; }}
                    />
                </div>
                {<div className="field">
                    <label htmlFor="email">Email <span className="muted">(optional)</span></label>
                    <input
                        id="email"
                        className="input"
                        type="email"
                        autoComplete="email"
                        value={email}
                        placeholder="you@school.edu"
                        onInput={lambda (e: any) { email = e.target.value; }}
                    />
                </div>
                    if mode == "register"
                    else None}
                <div className="field">
                    <label htmlFor="password">Password</label>
                    <input
                        id="password"
                        className="input"
                        type="password"
                        autoComplete={"current-password" if mode == "login" else "new-password"}
                        value={password}
                        placeholder={"Your password" if mode == "login" else "At least 8 characters"}
                        onInput={lambda (e: any) { password = e.target.value; }}
                    />
                </div>
                <ErrorBox message={problem} />
                <button
                    className="btn primary"
                    type="submit"
                    disabled={busy}
                    style={{"width": "100%", "padding": "11px"}}
                >
                    {<div className="spinner" style={{"borderTopColor": "#fff"}} />
                        if busy
                        else None}
                    {"Log in" if mode == "login" else "Create account"}
                </button>
                <p className="muted small" style={{"textAlign": "center", "marginBottom": "0"}}>
                    {"New here? " if mode == "login" else "Already have an account? "}
                    <a
                        href="#"
                        onClick={lambda (e: any) {
                            e.preventDefault();
                            mode = "register" if mode == "login" else "login";
                            problem = "";
                        }}
                    >{"Create an account" if mode == "login" else "Log in"}</a>
                </p>
            </form>
        </section>
    </div>;
}
