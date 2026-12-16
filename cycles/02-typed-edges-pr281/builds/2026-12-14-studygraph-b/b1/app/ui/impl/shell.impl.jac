impl AppShell(active: str = "", version: int = 0, children: any = None) -> JsxElement {
    has courses: list[CourseView] = [];
    has loading: bool = True;
    has error: str = "";
    has adding: bool = False;
    has draft: str = "";
    has saving: bool = False;
    has open: bool = False;
    has theme: str = "light";
    has who: str = "";

    async def load {
        error = "";
        try {
            ok = await signed_in();
            if not ok {
                navigate("/login");
                return;
            }
            who = await signed_in_as();
            got: list[CourseView] = await list_courses();
            courses = got;
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [version] entry {
        await load();
    }

    can with entry {
        t = current_theme();
        apply_theme(t);
        theme = t;
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        saving = True;
        error = "";
        try {
            made: CourseView = await create_course(name);
            courses = courses + [made];
            draft = "";
            adding = False;
            open = False;
            navigate("/course/" + made.id + "/notes");
        } except Exception as err {
            error = error_text(err);
        }
        saving = False;
    }

    async def leave {
        await sign_out();
        navigate("/login");
    }

    def flip {
        t = "light" if theme == "dark" else "dark";
        apply_theme(t);
        theme = t;
    }

    def go(id: str) {
        open = False;
        navigate("/course/" + id + "/notes");
    }

    items = [
        <button
            key={c.id}
            className={"course-link active" if c.id == active else "course-link"}
            onClick={lambda { go(c.id); }}
        >
            <span className={"dot " + mastery_level(c.mastery, 1 if c.mastery > 0 else 0)} />
            <span className="name">{c.name}</span>
            {<span className="badge" title="Concepts due for review">{c.due}</span>
                if c.due > 0
                else None}
        </button>
        for c in courses
    ];

    return <div className={"shell open" if open else "shell"}>
        <div className="backdrop" onClick={lambda { open = False; }} />
        <aside className="sidebar" aria-label="Courses">
            <div className="brand">
                <span className="brand-mark">◆</span>
                <span>StudyGraph</span>
            </div>
            <div className="side-section">
                <button
                    className={"course-link active" if active == "home" else "course-link"}
                    onClick={lambda {
                        open = False;
                        navigate("/");
                    }}
                ><span>🏠</span><span className="name">Overview</span></button>
                <div className="side-label">Courses</div>
                {<Spinner label="Loading courses…" /> if loading else None}
                {items}
                {<p className="muted small" style={{"padding": "0.3rem 0.6rem"}}>No courses yet.</p>
                    if not loading and len(courses) == 0
                    else None}
                {<form onSubmit={add} className="stack" style={{"padding": "0.5rem 0.3rem"}}>
                    <input
                        className="input"
                        autoFocus={True}
                        placeholder="e.g. Biology 101"
                        value={draft}
                        maxLength={80}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    />
                    <div className="row">
                        <button
                            className="btn primary sm"
                            type="submit"
                            disabled={saving or draft.strip() == ""}
                        >{"Adding…" if saving else "Add course"}</button>
                        <button
                            className="btn ghost sm"
                            type="button"
                            onClick={lambda {
                                adding = False;
                                draft = "";
                            }}
                        >Cancel</button>
                    </div>
                </form>
                    if adding
                    else <button
                        className="btn ghost sm"
                        style={{"margin": "0.4rem 0.2rem"}}
                        onClick={lambda { adding = True; }}
                    >＋ New course</button>}
                <div style={{"padding": "0 0.3rem"}}>
                    <ErrorBox message={error} onRetry={load} />
                </div>
            </div>
            <div className="side-foot">
                <button className="btn ghost sm" onClick={flip}>
                    {"☀️ Light mode" if theme == "dark" else "🌙 Dark mode"}
                </button>
                <div className="row small muted" style={{"padding": "0 0.3rem"}}>
                    <span>Signed in as <b>{who}</b></span>
                    <span className="spacer" />
                    <button className="btn ghost sm" onClick={leave}>Log out</button>
                </div>
            </div>
        </aside>
        <div className="main">
            <div className="topbar">
                <button
                    className="btn ghost sm"
                    aria-label="Open menu"
                    onClick={lambda { open = True; }}
                >☰</button>
                <span className="brand-mark">◆</span>
                <b>StudyGraph</b>
            </div>
            <div className="content">{children}</div>
        </div>
    </div>;
}
