impl NavItem(to: str, label: str, current: str, also: str = "") -> JsxElement {
    active = current == to
        or current.startswith(to + "/")
        or (also != "" and current.startswith(also));
    return <Link to={to} className={"nav-link" + (" active" if active else "")}>{label}</Link>;
}

impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has theme: str = "system";

    place = useLocation();
    path_now: str = place.pathname;

    async can with entry {
        saved: any = localStorage.getItem("larder-theme");
        if saved == "light" or saved == "dark" {
            theme = saved;
        }
        who = await signed_in_as();
        checked = True;
    }

    can with [theme] entry {
        if theme == "system" {
            document.documentElement.removeAttribute("data-theme");
            localStorage.removeItem("larder-theme");
        } else {
            document.documentElement.setAttribute("data-theme", theme);
            localStorage.setItem("larder-theme", theme);
        }
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/");
    }

    def cycle_theme {
        if theme == "system" {
            theme = "dark";
        } elif theme == "dark" {
            theme = "light";
        } else {
            theme = "system";
        }
    }

    theme_label = {"system": "Auto", "dark": "Dark", "light": "Light"}[theme];

    if not checked {
        return <div className="boot"><span className="spinner" aria-hidden="true"></span></div>;
    }
    if who == "" {
        return <AuthScreen onDone={lambda (name: str) { who = name; }} />;
    }
    return <div className="shell">
        <header className="topbar">
            <div className="topbar-inner">
                <Link to="/" className="brand"><span
                        className="brand-mark"
                        aria-hidden="true"
                    >L</span>Larder</Link>
                <nav className="nav" aria-label="Main">
                    <NavItem to="/larder" label="Larder" current={path_now} />
                    <NavItem to="/recipes" label="Recipes" current={path_now} also="/recipe/" />
                    <NavItem to="/import" label="Import" current={path_now} />
                    <NavItem to="/plan" label="Week plan" current={path_now} />
                    <NavItem to="/shopping" label="Shopping" current={path_now} />
                </nav>
                <div className="topbar-end">
                    <button
                        type="button"
                        className="btn btn-ghost btn-small"
                        onClick={cycle_theme}
                        aria-label={"Theme: " + theme_label + ". Switch theme"}
                        title="Switch theme"
                    >◐ {theme_label}</button>
                    <span className="who" title="Signed in">{who}</span>
                    <button
                        type="button"
                        className="btn btn-ghost btn-small"
                        onClick={leave}
                    >Log out</button>
                </div>
            </div>
        </header>
        <main className="content"><Outlet /></main>
    </div>;
}
