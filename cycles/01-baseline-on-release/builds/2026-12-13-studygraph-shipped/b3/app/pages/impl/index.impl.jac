impl page -> JsxPage {
    session = use_session();
    courses = session.overview.courses;
    due = sum([c.due for c in courses]);

    if not courses {
        return <Empty
            title="Start with a course"
            text="Name a course you're taking. Its notes, concept map, quizzes and tutor all live inside it."
        ><NewCourse onMade={lambda {}} /></Empty>;
    }
    return <div className="page">
        <header className="page-head">
            <h1>{f"{plural(due, 'concept')} to review" if due else "All caught up"}</h1>
            <p>
                {f"You're on a {session.overview.streak}-day study streak."
                    if session.overview.streak
                    else "Answer a quiz question today to start a study streak."}
            </p>
        </header>
        <ul className="course-grid">
            {[
                <li key={c.id} className="card">
                    <Link to={f"/course/{c.id}/notes"}><h2>{c.name}</h2></Link>
                    <p className="hint">
                        {f"{plural(c.notes, 'note')}, {plural(c.concepts, 'concept')}"
                            if c.notes
                            else "No notes yet"}
                    </p>
                    <MasteryBar mastery={c.mastery} label={f"Mastery of {c.name}"} />
                    <p className="split">
                        <span>{percent(c.mastery)} mastery</span>
                        {<Link to={f"/course/{c.id}/quiz"}>{f"Quiz {c.due} due"}</Link>
                            if c.due
                            else None}
                    </p>
                </li>
                for c in courses
            ]}
        </ul>
    </div>;
}
