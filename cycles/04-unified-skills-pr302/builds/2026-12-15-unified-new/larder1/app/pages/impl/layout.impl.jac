impl layout -> JsxLayout {
    has who: str = "";
    has checking: bool = True;
    has theme: str = stored_theme();
    has menu: bool = False;

    async can with entry {
        who = await signed_in_as();
        checking = False;
    }

    can with [theme] entry {
        if theme == "" {
            document.documentElement.removeAttribute("data-theme");
            localStorage.removeItem("larder_theme");
        } else {
            document.documentElement.setAttribute("data-theme", theme);
            localStorage.setItem("larder_theme", theme);
        }
    }

    def cycle_theme {
        dark_now = (
            theme == "dark"
            or (theme == "" and window.matchMedia("(prefers-color-scheme: dark)").matches)
        );
        theme = "light" if dark_now else "dark";
    }

    async def leave {
        await sign_out();
        who = "";
        menu = False;
    }

    location: any = useLocation();
    here_path: str = location.pathname;

    def is_here(to: str) -> bool {
        if to == "/" {
            return here_path == "/";
        }
        return here_path == to
            or here_path.startswith(to + "/")
            or (to == "/recipes" and here_path.startswith("/recipe/"));
    }

    links = [
        ["/", "Home"],
        ["/larder", "Larder"],
        ["/recipes", "Recipes"],
        ["/paste", "Paste a recipe"],
        ["/plan", "Week plan"],
        ["/shopping", "Shopping list"],
    ];

    themer = <button
        className="btn ghost icon"
        title="Switch light or dark"
        aria-label="Switch light or dark"
        onClick={cycle_theme}
    >◑</button>;

    if checking {
        return <div className="shell">
            <main className="content"><p className="muted">Loading…</p></main>
        </div>;
    }
    if who == "" {
        return <div className="shell">
            <div className="topright">{themer}</div>
            <AuthForm onDone={lambda (name: str) { who = name; }} />
        </div>;
    }
    return <div className="shell">
        <header className="topbar">
            <Link to="/" className="brand"><span className="logo">◐</span> Larder</Link>
            <button
                className="btn ghost icon menu-toggle"
                aria-label="Menu"
                onClick={lambda { menu = not menu; }}
            >☰</button>
            <nav className={"nav" + (" open" if menu else "")} onClick={lambda { menu = False; }}>
                {[
                    <Link
                        key={l[0]}
                        to={l[0]}
                        className={"navlink" + (" active" if is_here(l[0]) else "")}
                    >{l[1]}</Link>
                    for l in links
                ]}
            </nav>
            <div className="who">
                {themer}
                <span className="muted user">{who}</span>
                <button className="btn ghost small" onClick={leave}>Log out</button>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}

impl stored_theme -> str {
    saved: any = localStorage.getItem("larder_theme");
    if saved == "light" or saved == "dark" {
        return saved;
    }
    return "";
}
