impl layout -> JsxLayout {
    has phase: str = "loading";
    has user: str = "";
    has menu: bool = False;
    has theme: str = "light";

    loc = useLocation();
    path: str = loc.pathname;
    parts = path.split("/");
    current = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    async def check {
        try {
            who: str = await signed_in_name();
            user = who;
            phase = "in" if who != "" else "out";
        } except Exception as e {
            phase = "out";
        }
    }

    async can with entry {
        theme = start_theme();
        await check();
    }

    can with [path] entry {
        menu = False;
    }

    async def leave {
        await sign_out();
        user = "";
        phase = "out";
        navigate("/");
    }

    def flip {
        theme = toggle_theme(theme);
    }

    if phase == "loading" {
        return <div className="center-screen"><Spinner label="Loading StudyGraph…" /></div>;
    }
    if phase == "out" {
        return <AuthScreen onDone={check} />;
    }
    return <div className={"shell" + (" menu-open" if menu else "")}>
        <header className="topbar">
            <button
                className="icon-btn"
                aria-label="Open the course menu"
                onClick={lambda { menu = not menu; }}
            >☰</button>
            <span className="brand"><span
                    className="brand-mark"
                    aria-hidden="true"
                >◈</span> StudyGraph</span>
        </header>
        <aside className="sidebar">
            <Sidebar current={current} user={user} theme={theme} onTheme={flip} onSignOut={leave} />
        </aside>
        <div className="scrim" onClick={lambda { menu = False; }}></div>
        <main className="main"><Outlet /></main>
    </div>;
}
