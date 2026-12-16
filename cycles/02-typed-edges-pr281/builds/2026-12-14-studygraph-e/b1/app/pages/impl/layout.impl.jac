impl saved_theme -> str {
    kept = window.localStorage.getItem("sg-theme");
    if kept == "dark" or kept == "light" {
        return str(kept);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl course_in(path: str) -> str {
    parts = path.split("/");
    if len(parts) > 2 and parts[1] == "course" {
        return parts[2];
    }
    return "";
}

impl layout -> JsxLayout {
    has ready: bool = False;
    has user: str = "";
    has courses: list[CourseView] = [];
    has problem: str = "";
    has theme: str = saved_theme();
    has menuOpen: bool = False;
    has reloads: int = 0;

    loc = useLocation();
    activeId = course_in(str(loc.pathname));

    async can with entry {
        try {
            who = await signed_in_as();
            user = who;
        } except Exception as err {
            user = "";
        }
        ready = True;
    }

    can with entry {
        window.addEventListener("sg-courses", lambda (e: any) { reloads = reloads + 1; });
    }

    async can with [user, reloads] entry {
        if user != "" {
            try {
                got = await list_courses();
                courses = got;
                problem = "";
            } except RemoteError as err {
                problem = error_text(err);
            }
        }
    }

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
        window.localStorage.setItem("sg-theme", theme);
    }

    async def leave {
        try {
            await sign_out();
        } except Exception as err {
            problem = "";
        }
        user = "";
        courses = [];
        navigate("/");
    }

    if not ready {
        return <Spinner label="Opening StudyGraph..." />;
    }
    if user == "" {
        return <AuthScreen onSignedIn={lambda (who: str) { user = who; }} />;
    }
    return <div className="shell">
        <Sidebar
            courses={courses}
            activeId={activeId}
            user={user}
            theme={theme}
            isOpen={menuOpen}
            onToggleTheme={lambda { theme = "dark" if theme == "light" else "light"; }}
            onSignOut={leave}
            onClose={lambda { menuOpen = False; }}
            onChanged={lambda { reloads = reloads + 1; }}
        />
        <div
            className={"backdrop open" if menuOpen else "backdrop"}
            onClick={lambda { menuOpen = False; }}
        ></div>
        <div className="main">
            <div className="topbar">
                <button
                    className="btn ghost small"
                    aria-label="Open menu"
                    onClick={lambda { menuOpen = True; }}
                >☰</button>
                <strong>StudyGraph</strong>
            </div>
            <div className="content">
                <ErrorBox message={problem} onRetry={lambda { reloads = reloads + 1; }} />
                <Outlet />
            </div>
        </div>
    </div>;
}
