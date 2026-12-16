impl layout -> JsxLayout {
    has checked: bool = False;
    has authed: bool = False;
    has who: str = "";
    has courses: list[CourseInfo] = [];
    has loading: bool = True;
    has problem: str = "";
    has open: bool = False;
    has theme: str = "light";
    has draft: str = "";
    has creating: bool = False;
    has listener: Ref[any] = Ref(None);

    loc: any = useLocation();
    path = str(loc.pathname);

    async def load_courses {
        problem = "";
        try {
            courses = await list_courses();
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def start {
        try {
            ok: bool = await signed_in();
            authed = ok;
            if ok {
                who = await signed_in_name();
                await load_courses();
            }
        } except Exception as e {
            problem = err_text(e);
        }
        checked = True;
    }

    async def entered {
        authed = True;
        who = await signed_in_name();
        loading = True;
        await load_courses();
        navigate("/");
    }

    async def leave {
        await sign_out();
        authed = False;
        courses = [];
        open = False;
        navigate("/");
    }

    async def add_course(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" or creating {
            return;
        }
        creating = True;
        problem = "";
        try {
            made: CourseInfo = await create_course(name);
            draft = "";
            courses = courses + [made];
            open = False;
            navigate("/course/" + made.id + "/notes");
        } except Exception as err {
            problem = err_text(err);
        }
        creating = False;
    }

    def toggle_theme {
        nxt = "dark" if theme == "light" else "light";
        theme = nxt;
        document.documentElement.setAttribute("data-theme", nxt);
        localStorage.setItem("sg-theme", nxt);
        window.dispatchEvent(new(CustomEvent, "sg:theme"));
    }

    async can with entry {
        current = document.documentElement.getAttribute("data-theme");
        theme = "dark" if current == "dark" else "light";
        listener.current = lambda (e: any) { asyncio.create_task(load_courses()); };
        window.addEventListener("sg:courses", listener.current);
        await start();
    }

    can with exit {
        window.removeEventListener("sg:courses", listener.current);
    }

    if not checked {
        return <div style={{"minHeight": "100vh", "display": "grid", "placeItems": "center"}}>
            <Spinner label="Opening StudyGraph..." big={True} />
        </div>;
    }
    if not authed {
        return <AuthScreen onDone={entered} />;
    }
    return <div className="app-shell">
        <aside className={"sidebar open" if open else "sidebar"}>
            <Link to="/" className="brand" onClick={lambda { open = False; }}><span
                    className="brand-mark"
                ><Icon name="graph" size={18} /></span>StudyGraph
            </Link>
            <div className="sidebar-section"><span>Courses</span><span>{len(courses)}</span></div>
            <nav className="course-list" aria-label="Courses">
                {<div className="stack" style={{"padding": "6px"}}>
                    <div className="skeleton" style={{"height": "34px"}} />
                    <div className="skeleton" style={{"height": "34px"}} />
                </div>
                    if loading
                    else None}
                {<p
                    className="muted small"
                    style={{"padding": "6px 10px"}}
                >No courses yet. Create one below.</p>
                    if not loading and len(courses) == 0
                    else None}
                {[
                    <Link
                        key={c.id}
                        to={"/course/" + c.id + "/notes"}
                        className={"course-link active" if path.startswith("/course/" + c.id) else "course-link"}
                        onClick={lambda { open = False; }}
                    >
                        <span
                            className="course-dot"
                            style={{"background": band_color(band(c.mastery, 1 if c.mastery > 0 else 0))}}
                        />
                        <span className="name">{c.name}</span>
                        {<span className="badge accent" title="Concepts due for review">
                            {c.due_count}
                        </span>
                            if c.due_count > 0
                            else <span className="count">{c.concept_count}</span>}
                    </Link>
                    for c in courses
                ]}
            </nav>
            <form className="new-course" onSubmit={add_course}>
                <input
                    className="input"
                    placeholder="New course, e.g. Biology 101"
                    aria-label="New course name"
                    value={draft}
                    maxLength={80}
                    onInput={lambda (e: any) { draft = e.target.value; }}
                />
                <button
                    className="btn primary icon"
                    type="submit"
                    aria-label="Create course"
                    disabled={creating or draft.strip() == ""}
                ><Icon name="plus" /></button>
            </form>
            <div className="sidebar-foot">
                <div className="user-chip">
                    <span className="avatar">{who[:1] if who != "" else "?"}</span>
                    <span style={{"overflow": "hidden", "textOverflow": "ellipsis"}}>{who}</span>
                </div>
                <button
                    className="btn ghost icon"
                    aria-label="Toggle dark mode"
                    title="Toggle dark mode"
                    onClick={toggle_theme}
                ><Icon name={"sun" if theme == "dark" else "moon"} /></button>
                <button
                    className="btn ghost icon"
                    aria-label="Log out"
                    title="Log out"
                    onClick={leave}
                ><Icon name="logout" /></button>
            </div>
        </aside>
        <div
            className={"backdrop open" if open else "backdrop"}
            onClick={lambda { open = False; }}
        />
        <div className="main">
            <header className="topbar">
                <button
                    className="btn ghost icon"
                    aria-label="Open menu"
                    onClick={lambda { open = True; }}
                ><Icon name="menu" /></button>
                <strong>StudyGraph</strong>
                <span className="spacer" />
                <button
                    className="btn ghost icon"
                    aria-label="Toggle dark mode"
                    onClick={toggle_theme}
                ><Icon name={"sun" if theme == "dark" else "moon"} /></button>
            </header>
            <main className="content">
                <ErrorBox
                    message={problem}
                    onRetry={lambda { asyncio.create_task(load_courses()); }}
                />
                <Outlet />
            </main>
        </div>
    </div>;
}
