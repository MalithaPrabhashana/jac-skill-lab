impl layout -> JsxLayout {
    has me: Me | None = None;

    async can with entry {
        if await signed_in() {
            try {
                me = await whoami();
            } except RemoteError {
                me = None;
            }
        }
    }

    async def leave {
        await sign_out();
        window.location.assign("/signin");
    }

    return <div class="shell">
        <header class="bar">
            <Link to="/" class="brand">Tripsplit</Link>
            {<div class="who">
                <span class="who-name">{me.email}</span>
                <button class="ghost small" onClick={leave}>Sign out</button>
            </div>
                if me is not None
                else None}
        </header>
        <main class="content"><Outlet /></main>
    </div>;
}
