impl page -> JsxPage {
    has who: Me | None = None;
    has ready: bool = False;

    async def load {
        if await signed_in() {
            who = await me();
        } else {
            who = None;
        }
        ready = True;
    }

    async def leave {
        await sign_out();
        who = None;
    }

    async can with entry {
        await load();
    }

    return <>
        {<p class="muted">Loading…</p>
            if not ready
            else (
                <AuthForm onDone={load} /> if who is None else <Home who={who} onSignOut={leave} />
            )}
    </>;
}
