impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has refresh: int = 0;
    has menuOpen: bool = False;
    has listener: Ref[any] = Ref(None);

    loc = useLocation();
    parts = str(loc.pathname).split("/");
    current = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    async def check {
        name: str = await signed_in_as();
        who = name;
        checked = True;
    }

    async can with entry {
        listener.current = lambda (e: any) { refresh = Date.now(); };
        window.addEventListener("sg-courses", listener.current);
        await check();
    }

    can with exit {
        window.removeEventListener("sg-courses", listener.current);
    }

    can with [current] entry {
        refresh = Date.now();
    }

    async def leave {
        await sign_out();
        who = "";
        navigate("/");
    }

    if not checked {
        return <div className="boot"><span className="spinner" /></div>;
    }
    if who == "" {
        return <AuthScreen onDone={check} />;
    }
    return <div className={"shell" + (" menu-open" if menuOpen else "")}>
        <header className="topbar">
            <button
                className="icon-btn"
                aria-label="Open the course list"
                onClick={lambda { menuOpen = True; }}
            >☰</button>
            <span className="brand">
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </span>
            <ThemeToggle />
        </header>
        <aside className="sidebar">
            <Sidebar
                current={current}
                user={who}
                refresh={refresh}
                onSignOut={leave}
                onPick={lambda { menuOpen = False; }}
            />
        </aside>
        <div className="scrim" onClick={lambda { menuOpen = False; }} />
        <main className="main"><Outlet /></main>
    </div>;
}
