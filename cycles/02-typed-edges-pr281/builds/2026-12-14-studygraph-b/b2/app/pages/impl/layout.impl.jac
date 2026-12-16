impl layout -> JsxLayout {
    has who: str = "";
    has checked: bool = False;
    has courses: list[CourseView] = [];
    has loadError: str = "";
    has theme: str = "light";
    has menu: bool = False;
    has listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path: str = loc.pathname;
    parts = path.split("/");
    activeId = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    async def load_courses {
        try {
            got = await list_courses();
            courses = got;
            loadError = "";
        } except RemoteError as err {
            loadError = "Could not load your courses: " + err.detail;
        }
    }

    def refresh {
        asyncio.create_task(load_courses());
    }

    async def start {
        me = await signed_in_as();
        who = me;
        checked = True;
        if me != "" {
            await load_courses();
        }
    }

    def apply_theme(next: str) {
        theme = next;
        document.documentElement.setAttribute("data-theme", next);
        localStorage.setItem("studygraph-theme", next);
    }

    def toggle_theme {
        apply_theme("light" if theme == "dark" else "dark");
    }

    async def leave {
        await sign_out();
        who = "";
        courses = [];
        navigate("/");
    }

    def signed_in {
        asyncio.create_task(start());
        navigate("/");
    }

    can with entry {
        saved: any = localStorage.getItem("studygraph-theme");
        first = "light";
        if saved == "dark" or saved == "light" {
            first = str(saved);
        } elif window.matchMedia("(prefers-color-scheme: dark)").matches {
            first = "dark";
        }
        apply_theme(first);
        listener.current = lambda (e: any) { refresh(); };
        window.addEventListener("studygraph:courses", listener.current);
        asyncio.create_task(start());
    }

    can with exit {
        window.removeEventListener("studygraph:courses", listener.current);
    }

    if not checked {
        return <div className="loading" style={{"justifyContent": "center", "height": "100%"}}>
            <span className="spinner"></span>
            <span>Opening StudyGraph…</span>
        </div>;
    }
    if who == "" {
        return <AuthScreen onDone={signed_in} />;
    }
    return <div className="shell">
        <div className={"scrim open" if menu else "scrim"} onClick={lambda { menu = False; }}></div>
        <Sidebar
            courses={courses}
            activeId={activeId}
            who={who}
            theme={theme}
            open={menu}
            loadError={loadError}
            onToggleTheme={toggle_theme}
            onSignOut={lambda { asyncio.create_task(leave()); }}
            onChanged={refresh}
            onClose={lambda { menu = False; }}
        />
        <main className="main">
            <div className="topbar">
                <button
                    className="btn ghost"
                    onClick={lambda { menu = True; }}
                    aria-label="Open menu"
                >☰</button>
                <strong>StudyGraph</strong>
            </div>
            <div className="content"><Outlet /></div>
        </main>
    </div>;
}
