"""Page parts shared by the site's pages: the form a visitor creates an account or signs in with."""

import from "@jac/runtime" { RemoteRejected, sign_in_asks, sign_in_with }

def:pub SignIn -> JsxElement {
    has email: str = "";
    has password: str = "";
    has said: str = "";

    async def go(kind: str) {
        said = "";
        try {
            asks = await sign_in_asks();
            action = [a for a in asks.actions if a.name == kind][0];
            who = email.strip().lower();
            await sign_in_with(action, {"username": who, "email": who, "password": password});
            window.location.reload();
        } except RemoteRejected as e {
            said = e.detail;
        }
    }

    return <form class="card" onSubmit={lambda (e: any) { e.preventDefault(); }}>
        <h2>Sign in to Tripsplit</h2>
        <label>Email
            <input type="email" value={email} onInput={lambda (e: any) { email = e.target.value; }} />
        </label>
        <label>Password
            <input type="password" value={password} onInput={lambda (e: any) { password = e.target.value; }} />
        </label>
        <div class="row">
            <button type="button" onClick={lambda { go("login") }}>Sign in</button>
            <button type="button" class="ghost" onClick={lambda { go("register") }}>Create account</button>
        </div>
        <p class="error">{said}</p>
    </form>;
}
