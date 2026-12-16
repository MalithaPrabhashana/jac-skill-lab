impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "light";

    async can with entry {
        kept = localStorage.getItem("larder-theme");
        if kept == "dark" or kept == "light" {
            theme = kept;
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            theme = "dark";
        }
        who = await signed_in_as();
        ready = True;
    }

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
    }

    def flip {
        theme = "light" if theme == "dark" else "dark";
        localStorage.setItem("larder-theme", theme);
    }

    async def logout {
        await sign_out();
        who = "";
        navigate("/");
    }

    return <div class="shell">
        <header class="topbar">
            <div class="topbar-inner">
                <Link to="/" class="brand">Larder</Link>
                {<nav class="nav">
                    <Link to="/">Larder</Link>
                    <Link to="/recipes">Recipes</Link>
                    <Link to="/paste">Paste a recipe</Link>
                    <Link to="/plan">Week plan</Link>
                    <Link to="/shopping">Shopping list</Link>
                </nav>
                    if who != ""
                    else None}
                <div class="top-actions">
                    <button
                        class="btn ghost small"
                        onClick={flip}
                        aria-label="Switch light or dark"
                    >{"☀ Light" if theme == "dark" else "☾ Dark"}</button>
                    {<span class="who">{who}</span> if who != "" else None}
                    {<button class="btn ghost small" onClick={logout}>Log out</button>
                        if who != ""
                        else None}
                </div>
            </div>
        </header>
        <main class="content">
            {(
                (<Outlet /> if who != "" else <LoginForm onDone={lambda (u: str) { who = u; }} />)
                    if ready
                    else <Spinner label="Loading" />
            )}
        </main>
    </div>;
}
