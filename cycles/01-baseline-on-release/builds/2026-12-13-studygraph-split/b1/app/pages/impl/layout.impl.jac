impl layout -> JsxLayout {
    loc: any = useLocation();
    path: str = loc.pathname;
    has ready: bool = False;
    has authed: bool = False;
    has user: str = "";
    has courses: list[CourseInfo] = [];
    has courses_loading: bool = True;
    has open: bool = False;
    has dark: bool = False;
    has listener: Ref[any] = Ref(None);

    parts = path.split("/");
    current = parts[2]
        if len(parts) > 2 and parts[1] == "course"
        else ("home" if path == "/" else "");
    on_login = path == "/login";

    async def load_courses {
        try {
            courses = await list_courses();
        } except RemoteError as e {
            courses = [];
        }
        courses_loading = False;
    }

    async can with [path, authed] entry {
        ok = await signed_in();
        if not ok {
            authed = False;
            ready = True;
            if path != "/login" {
                navigate("/login");
            }
            return;
        }
        if path == "/login" {
            navigate("/");
        }
        if not authed {
            user = await signed_in_as();
            authed = True;
            await load_courses();
        }
        ready = True;
    }

    can with entry {
        saved = localStorage.getItem("sg-theme");
        is_dark = False;
        if saved == "dark" {
            is_dark = True;
        } elif saved != "light" {
            is_dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
        }
        dark = is_dark;
        document.documentElement.setAttribute("data-theme", "dark" if is_dark else "light");
        listener.current = lambda (e: any) { asyncio.create_task(load_courses()); };
        window.addEventListener("sg:courses", listener.current);
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    def toggle_theme {
        next = not dark;
        dark = next;
        localStorage.setItem("sg-theme", "dark" if next else "light");
        document.documentElement.setAttribute("data-theme", "dark" if next else "light");
    }

    async def logout {
        await sign_out();
        authed = False;
        user = "";
        courses = [];
        courses_loading = True;
        navigate("/login");
    }

    if on_login {
        return <Outlet />;
    }
    if not ready or not authed {
        return <div className="auth-wrap"><Spinner label="Loading StudyGraph…" big={True} /></div>;
    }
    return <div className="shell">
        <Sidebar
            courses={courses}
            current={current}
            user={user}
            dark={dark}
            open={open}
            loading={courses_loading}
            onToggleTheme={toggle_theme}
            onLogout={logout}
            onClose={lambda { open = False; }}
        />
        <div className="main">
            <div className="topbar">
                <button
                    className="btn ghost icon"
                    aria-label="Open menu"
                    onClick={lambda { open = True; }}
                >☰</button>
                <span>StudyGraph</span>
            </div>
            <main className="content"><Outlet /></main>
        </div>
    </div>;
}
