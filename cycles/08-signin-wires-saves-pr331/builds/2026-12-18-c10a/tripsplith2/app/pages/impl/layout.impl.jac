impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    async can with entry {
        who = await signed_in_as();
        ready = True;
    }

    async def enter {
        if await sign_in() {
            who = await signed_in_as();
        }
    }

    async def leave {
        await sign_out();
        who = "";
    }

    return <div class="frame">
        <header class="bar">
            <a class="brand" href="/">Tripsplit</a>
            {<div class="row">
                <span class="muted">{who}</span>
                <button class="quiet" onClick={leave}>Sign out</button>
            </div>
                if who != ""
                else <span></span>}
        </header>
        {<Outlet />
            if who != ""
            else <section class="card gate">
                <p>
                    {"Loading..."
                        if not ready
                        else "Sign in or create an account to see your trips."}
                </p>
                {<button onClick={enter} disabled={not ready}>Sign in</button>}
            </section>}
    </div>;
}
