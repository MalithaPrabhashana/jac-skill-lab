impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "";

    on_login = window.location.pathname == "/login";

    async can with entry {
        stored: any = localStorage.getItem("larder-theme");
        dark_now: bool = window.matchMedia("(prefers-color-scheme: dark)").matches;
        theme = stored
            if stored == "dark" or stored == "light"
            else ("dark" if dark_now else "light");
        who = await signed_in_as();
        checked = True;
        if who == "" and window.location.pathname != "/login" {
            window.location.replace("/login");
        }
    }

    def flip_theme {
        theme = "light" if theme == "dark" else "dark";
        document.documentElement.setAttribute("data-theme", theme);
        localStorage.setItem("larder-theme", theme);
    }

    async def leave {
        await sign_out();
        window.location.assign("/login");
    }

    return <div class="shell">
        <header class="topbar">
            <div class="topbar-inner">
                <Link to="/" class="brand"><span
                        class="brand-mark"
                        aria-hidden="true"
                    >L</span>Larder</Link>
                {<nav class="nav" aria-label="Main">
                    <Link to="/">Recipes</Link>
                    <Link to="/larder">Larder</Link>
                    <Link to="/paste">Paste a recipe</Link>
                    <Link to="/plan">Week plan</Link>
                </nav>
                    if who != ""
                    else None}
                <div class="topbar-end">
                    <button
                        type="button"
                        class="btn ghost icon"
                        aria-label={"Switch to " + ("light" if theme == "dark" else "dark") + " mode"}
                        title="Switch theme"
                        onClick={flip_theme}
                    >{"☀" if theme == "dark" else "☾"}</button>
                    {<span class="who"><span class="muted small">Signed in as</span> <strong>
                            {who}
                        </strong><button
                            type="button"
                            class="btn ghost"
                            onClick={leave}
                        >Log out</button></span>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main class="content">
            {<Outlet />
                if checked and (who != "" or on_login)
                else <Spinner label="Opening your larder…" />}
        </main>
    </div>;
}
