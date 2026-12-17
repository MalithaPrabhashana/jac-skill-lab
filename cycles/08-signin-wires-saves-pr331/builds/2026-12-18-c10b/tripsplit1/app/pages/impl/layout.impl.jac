impl layout -> JsxLayout {
    has who: str = "";

    async can with entry {
        name = await signed_in_as();
        if name == "" {
            if window.location.pathname != "/signin" {
                window.location.replace("/signin");
            }
        } elif window.location.pathname == "/signin" {
            window.location.replace("/");
        } else {
            who = await whoami();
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
                <span class="email">{who}</span>
                <button type="button" class="ghost" onClick={leave}>Sign out</button>
            </div>
                if who != ""
                else None}
        </header>
        <Outlet />
    </div>;
}
