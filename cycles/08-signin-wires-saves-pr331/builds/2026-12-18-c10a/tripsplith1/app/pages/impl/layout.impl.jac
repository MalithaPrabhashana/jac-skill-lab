impl layout -> JsxLayout {
    has ready: bool = False;
    has signed: bool = False;
    has who: str = "";

    async can with entry {
        signed = await signed_in();
        if signed {
            mine: Profile = await ensure_me("");
            who = mine.name;
        }
        ready = True;
    }

    async def enter(name: str) {
        who = name;
        signed = True;
    }

    async def leave {
        await sign_out();
        signed = False;
        who = "";
    }

    return <p class="lede">Loading…</p>
        if not ready
        else (
            <main class="shell"><AuthForm onDone={enter} /></main>
                if not signed
                else <div class="shell">
                    <header class="top">
                        <Link to="/" class="brand">Tripsplit</Link>
                        <span class="who">{who}</span>
                        <button class="ghost" onClick={leave}>Sign out</button>
                    </header>
                    <main><Outlet /></main>
                </div>
        );
}
