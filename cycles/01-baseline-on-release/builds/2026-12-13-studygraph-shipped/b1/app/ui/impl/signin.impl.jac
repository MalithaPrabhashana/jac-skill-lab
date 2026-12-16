impl SignIn(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement {
    has joining: bool = False;
    has name: str = "";
    has password: str = "";
    has problem: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        busy = True;
        problem = "";
        wanted = "register" if joining else "login";
        try {
            asks: any = await sign_in_asks();
            action = [a for a in asks.actions if a.name == wanted][0];
            await sign_in_with(action, {"username": name.strip().lower(), "password": password});
            await onDone();
        } except RemoteError as err {
            problem = told(err);
        }
        busy = False;
    }

    return <main className="welcome">
        <section className="pitch">
            <Brand />
            <h1>See what you know, and what you don't yet.</h1>
            <p>
                Upload lecture notes, a PDF or a photo of the whiteboard. StudyGraph maps the
                concepts inside, quizzes you on the weak ones and answers questions from your
                notes alone.
            </p>
            <svg className="pitch-map" viewBox="0 0 420 210" aria-hidden="true">
                <path d="M70 150 165 60 290 95 360 40M165 60 190 165 290 95M70 150 190 165" />
                <g className="strong">
                    <circle cx="165" cy="60" r="15" />
                    <text x="165" y="34">Chloroplast</text>
                </g>
                <g className="weak">
                    <circle cx="70" cy="150" r="12" />
                    <text x="70" y="182">Photolysis</text>
                </g>
                <g className="learning">
                    <circle cx="290" cy="95" r="17" />
                    <text x="290" y="132">Calvin cycle</text>
                </g>
                <g className="strong">
                    <circle cx="190" cy="165" r="11" />
                    <text x="190" y="196">ATP</text>
                </g>
                <g className="weak">
                    <circle cx="360" cy="40" r="11" />
                    <text x="360" y="20">RuBisCO</text>
                </g>
            </svg>
        </section>
        <form className="card signin" onSubmit={submit}>
            <h2>{"Create your account" if joining else "Log in"}</h2>
            <label>Username<input
                    value={name}
                    onInput={lambda (e: any) { name = e.target.value; }}
                    autoComplete="username"
                    autoCapitalize="none"
                    required
                /></label>
            <label>Password<input
                    type="password"
                    value={password}
                    onInput={lambda (e: any) { password = e.target.value; }}
                    autoComplete={"new-password" if joining else "current-password"}
                    required
                /></label>
            {<p className="hint">At least 8 characters.</p> if joining else None}
            {<Problem message={problem} /> if problem != "" else None}
            <button type="submit" className="primary" disabled={busy}>
                {"Create account" if joining else "Log in"}
            </button>
            <button
                type="button"
                className="link"
                onClick={lambda {
                    joining = not joining;
                    problem = "";
                }}
            >{"I already have an account" if joining else "New here? Create an account"}</button>
        </form>
    </main>;
}

impl Brand -> JsxElement {
    return <span className="brand"><svg viewBox="0 0 32 32" aria-hidden="true">
            <path d="M8 22 16 8l9 13" />
            <circle className="weak" cx="8" cy="22" r="4.5" />
            <circle className="learning" cx="16" cy="8" r="4.5" />
            <circle className="strong" cx="25" cy="21" r="4.5" />
        </svg>
        StudyGraph
    </span>;
}
