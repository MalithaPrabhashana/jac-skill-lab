impl stored(key: str, fallback: str) -> str {
    got: any = localStorage.getItem(key);
    if not got {
        return fallback;
    }
    return str(got);
}

impl apply_theme(theme: str) {
    document.documentElement.setAttribute("data-theme", theme);
    localStorage.setItem("sg_theme", theme);
}

impl page -> JsxPage {
    has ready: bool = False;
    has user: str = "";
    has courses: list[CourseInfo] = [];
    has loaded: bool = False;
    has load_error: str = "";
    has selected: str = "";
    has tab: str = "notes";
    has theme: str = "light";
    has menu: bool = False;
    has creating: bool = False;
    has action_error: str = "";
    has first_name: str = "";

    async def load_courses(prefer: str) {
        load_error = "";
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
            ids = [c.id for c in got];
            pick = prefer if prefer in ids else (ids[0] if len(ids) > 0 else "");
            selected = pick;
            if pick != "" {
                localStorage.setItem("sg_course", pick);
            }
        } except RemoteError as e {
            load_error = error_text(e);
        }
        loaded = True;
    }

    async def refresh {
        try {
            got: list[CourseInfo] = await list_courses();
            courses = got;
        } except RemoteError as e {
            action_error = error_text(e);
        }
    }

    async can with entry {
        dark_default = window.matchMedia("(prefers-color-scheme: dark)").matches;
        t = stored("sg_theme", "dark" if dark_default else "light");
        theme = t;
        apply_theme(t);
        tab = stored("sg_tab", "notes");
        who = await signed_in_as();
        user = who;
        ready = True;
        if who != "" {
            await load_courses(stored("sg_course", ""));
        }
    }

    async def signed(who: str) {
        user = who;
        loaded = False;
        await load_courses(stored("sg_course", ""));
    }

    async def logout {
        await sign_out();
        user = "";
        courses = [];
        selected = "";
        loaded = False;
    }

    def toggle_theme {
        t = "light" if theme == "dark" else "dark";
        theme = t;
        apply_theme(t);
    }

    def choose(cid: str) {
        selected = cid;
        menu = False;
        localStorage.setItem("sg_course", cid);
    }

    def choose_tab(t: str) {
        tab = t;
        localStorage.setItem("sg_tab", t);
    }

    async def create(name: str) {
        creating = True;
        action_error = "";
        try {
            made: CourseInfo = await create_course(name);
            courses = courses + [made];
            selected = made.id;
            tab = "notes";
            menu = False;
            localStorage.setItem("sg_course", made.id);
            localStorage.setItem("sg_tab", "notes");
        } except RemoteError as e {
            action_error = error_text(e);
        }
        creating = False;
    }

    async def rename(cid: str, old: str) {
        name: any = window.prompt("Rename course", old);
        if not name or str(name).strip() == "" {
            return;
        }
        try {
            await rename_course(cid, str(name));
            await refresh();
        } except RemoteError as e {
            action_error = error_text(e);
        }
    }

    async def remove(cid: str, name: str) {
        if not window.confirm(
            f"Delete the course \"{name}\" with all its notes, concepts, quizzes and chat? This "
            f"cannot be undone.",
        ) {
            return;
        }
        try {
            await delete_course(cid);
            await load_courses("");
        } except RemoteError as e {
            action_error = error_text(e);
        }
    }

    if not ready {
        return <div className="auth-wrap"><Spinner label="Starting StudyGraph..." /></div>;
    }
    if user == "" {
        return <AuthScreen
            on_signed_in={lambda (who: str) { asyncio.create_task(signed(who)); }}
        />;
    }

    current_list = [c for c in courses if c.id == selected];
    current: CourseInfo | None = current_list[0] if len(current_list) > 0 else None;

    return <div className="shell">
        <Sidebar
            courses={courses}
            selected={selected}
            user={user}
            theme={theme}
            is_open={menu}
            creating={creating}
            on_select={choose}
            on_create={lambda (name: str) { asyncio.create_task(create(name)); }}
            on_theme={toggle_theme}
            on_logout={lambda { asyncio.create_task(logout()); }}
        />
        <div
            className={"backdrop open" if menu else "backdrop"}
            onClick={lambda { menu = False; }}
        />
        <main className="main">
            <div className="topbar">
                <button
                    className="btn ghost icon menu-btn"
                    aria-label="Open courses"
                    onClick={lambda { menu = True; }}
                >☰</button>
                <h1>{current.name if current is not None else "StudyGraph"}</h1>
                {<span className="badge">{current.notes} notes · {current.concepts} concepts</span>
                    if current is not None
                    else None}
                <span className="spacer" />
                {<div className="row">
                    <button
                        className="btn ghost sm"
                        onClick={lambda { asyncio.create_task(rename(current.id, current.name)); }}
                    >Rename</button>
                    <button
                        className="btn ghost sm danger"
                        onClick={lambda { asyncio.create_task(remove(current.id, current.name)); }}
                    >Delete</button>
                </div>
                    if current is not None
                    else None}
            </div>
            {<div style={{"padding": "10px 24px 0"}}>
                <ErrorBox
                    message={action_error}
                    on_retry={lambda {
                        action_error = "";
                        asyncio.create_task(refresh());
                    }}
                />
            </div>
                if action_error != ""
                else None}
            {(<nav className="tabs" role="tablist">
                {[
                    <button
                        key={t[0]}
                        role="tab"
                        className={"tab on" if tab == t[0] else "tab"}
                        onClick={lambda { choose_tab(t[0]); }}
                    >{t[1]}</button>
                    for t in TABS
                ]}
            </nav>)
                if current is not None
                else None}
            {<div className="content">
                {<Spinner label="Loading your courses..." /> if not loaded else None}
                {<ErrorBox
                    message={load_error}
                    on_retry={lambda { asyncio.create_task(load_courses(selected)); }}
                />
                    if load_error != ""
                    else None}
                {<Empty
                    icon="🎓"
                    title="Create your first course"
                    text="Courses keep their own notes, concepts, quizzes and chat. Start with something like “Biology 101”."
                >
                    <form
                        className="row"
                        style={{"justifyContent": "center"}}
                        onSubmit={lambda (e: any) {
                            e.preventDefault();
                            asyncio.create_task(create(first_name));
                        }}
                    >
                        <input
                            className="input"
                            style={{"maxWidth": "240px"}}
                            placeholder="e.g. Biology 101"
                            value={first_name}
                            onInput={lambda (e: any) { first_name = e.target.value; }}
                        />
                        <button
                            className="btn primary"
                            type="submit"
                            disabled={creating or first_name.strip() == ""}
                        >＋ Create</button>
                    </form>
                </Empty>
                    if loaded and load_error == "" and len(courses) == 0
                    else None}
            </div>
                if current is None
                else None}
            {<div className="content">
                <NotesTab
                    key={current.id}
                    course={current}
                    on_changed={lambda { asyncio.create_task(refresh()); }}
                />
            </div>
                if current is not None and tab == "notes"
                else None}
            {<div className="content flush">
                <MapTab
                    key={current.id}
                    course={current}
                    on_changed={lambda { asyncio.create_task(refresh()); }}
                />
            </div>
                if current is not None and tab == "map"
                else None}
            {<div className="content">
                <QuizTab
                    key={current.id}
                    course={current}
                    on_changed={lambda { asyncio.create_task(refresh()); }}
                />
            </div>
                if current is not None and tab == "quiz"
                else None}
            {<div className="content flush"><TutorTab key={current.id} course={current} /></div>
                if current is not None and tab == "tutor"
                else None}
            {<div className="content"><ProgressTab key={current.id} course={current} /></div>
                if current is not None and tab == "progress"
                else None}
        </main>
    </div>;
}
