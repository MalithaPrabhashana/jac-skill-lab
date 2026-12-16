impl page -> JsxPage {
    has courses: list[CourseCard] | None = None;
    has days: int = 0;
    has problem: str = "";

    async def load {
        problem = "";
        try {
            courses = await list_courses();
            days = await my_streak(zone());
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        document.title = "StudyGraph";
        await load();
    }

    return <div className="home-page">
        <header className="home-head">
            <h1>Your courses</h1>
            {<StreakBadge days={days} /> if days > 0 else None}
        </header>
        {<Problem message={problem} onRetry={load} /> if problem != "" else None}
        {<Busy label="Loading your courses" /> if courses is None and problem == "" else None}
        {(
            <Empty
                icon="notes"
                title="Start with one course"
                text="Give it the name on your timetable. Its notes, concept map, quizzes and tutor all live inside it."
            />
                if courses == []
                else None
        )}
        <div className="course-grid">
            {[
                <Link key={c.id} to={f"/course/{c.id}/notes"} className="card course-card">
                    <h2>{c.name}</h2>
                    <p className="hint">
                        {f"{count(c.notes, 'note', 'notes')} · "
                            f"{count(c.concepts, 'concept', 'concepts')} · {c.due} due"}
                    </p>
                    {<MasteryBar mastery={c.mastery} label={f"Mastery of {c.name}"} />
                        if c.concepts > 0
                        else None}
                </Link>
                for c in courses or []
            ]}
        </div>
        <NewCourse />
    </div>;
}
