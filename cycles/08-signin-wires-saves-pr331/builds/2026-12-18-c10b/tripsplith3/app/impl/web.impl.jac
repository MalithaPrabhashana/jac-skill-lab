impl app(children: any) -> JsxElement {
    has who: str = "";
    has name: str = "";
    has ready: bool = False;

    async def refresh {
        who = await signed_in_as();
        name = await me() if who != "" else "";
        ready = True;
    }

    async def leave {
        await sign_out();
        who = "";
        name = "";
    }

    async can with entry {
        await refresh();
    }

    return <div>
        <header class="bar">
            <a class="brand" href="/">Tripsplit</a>
            {<div class="row">
                <span class="muted">{name}</span>
                <button onClick={leave}>Sign out</button>
            </div>
                if who != ""
                else <span></span>}
        </header>
        <main class="app">
            {(children if who != "" else <SignIn done={refresh} />)
                if ready
                else <p class="muted">Loading...</p>}
        </main>
    </div>;
}
