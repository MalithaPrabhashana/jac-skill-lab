impl page -> JsxPage {
    has courses: list[CourseView] = [];
    has stats: OverviewView | None = None;
    has loading: bool = True;
    has error: str = "";

    async def load {
        error = "";
        try {
            got: OverviewView = await overview();
            stats = got;
            courses = got.courses;
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    cards = [
        <button
            key={c.id}
            className="card course-card"
            style={{"textAlign": "left", "cursor": "pointer"}}
            onClick={lambda { navigate("/course/" + c.id + "/notes"); }}
        >
            <div className="row">
                <span className={"dot " + mastery_level(c.mastery, 1 if c.mastery > 0 else 0)} />
                <h3 style={{"margin": "0"}}>{c.name}</h3>
            </div>
            <p
                className="muted small"
                style={{"margin": "0.4rem 0"}}
            >{c.notes} notes · {c.concepts} concepts · {c.due} due</p>
            <div className="progress"><div style={{"width": percent(c.mastery)}} /></div>
            <p className="small muted" style={{"margin": "0.3rem 0 0"}}>Mastery {percent(
                    c.mastery
                )}</p>
        </button>
        for c in courses
    ];

    return <AppShell active="home">
        <h1>Overview</h1>
        <p className="muted">Pick a course to study, or create one from the sidebar.</p>
        <ErrorBox message={error} onRetry={load} />
        {<div className="overview-stats progress-page">
            <div className="stat-grid">
                <StatTile
                    label="Study streak"
                    value={str(stats.streak) + (" day" if stats.streak == 1 else " days")}
                    note={("Studied today ✓" if stats.studied_today else "Study today to keep it going") + " · best " + str(stats.best_streak)}
                />
                <StatTile
                    label="Quizzes taken"
                    value={str(stats.quizzes)}
                    note="across all courses"
                />
                <StatTile label="Courses" value={str(len(courses))} note="" />
            </div>
            <DayBars days={stats.days} metric="quizzes" title="Quizzes over time" />
        </div>
            if stats is not None and len(courses) > 0
            else None}
        {<Spinner /> if loading else None}
        {<EmptyState
            icon="📚"
            title="Create your first course"
            text="Courses keep their own notes, concept map and quiz history. Use “＋ New course” in the sidebar, for example “Biology 101”."
        />
            if not loading and error == "" and len(courses) == 0
            else <div className="note-grid">{cards}</div>}
    </AppShell>;
}
