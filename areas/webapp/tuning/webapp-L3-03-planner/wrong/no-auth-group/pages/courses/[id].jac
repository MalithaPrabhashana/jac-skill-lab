import from "@jac/runtime" { Link, useParams }
import from planner.models { Course, Assignment }
import from planner.api { get_course, add_assignment, course_assignments, set_done }

def:pub CoursePage -> JsxPage {
    has course: Course | None = None,
        items: list[Assignment] = [],
        title: str = "",
        due: str = "",
        error: str = "";
    params = useParams();
    courseId = params["id"];

    can with entry { load(); }

    async def load {
        course = await get_course(courseId);
        items = await course_assignments(courseId);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        a = await add_assignment(courseId, title, due);
        if a is None {
            error = "Assignment not added";
            return;
        }
        error = "";
        title = "";
        due = "";
        await load();
    }

    async def finish(id: str) {
        await set_done(id, True);
        await load();
    }

    if course is None {
        return <div><p>Loading</p><Link to="/">Back</Link></div>;
    }
    open = len([a for a in items if not a.done]);
    <div>
        <Link to="/">Back</Link>
        <h1>{course.name}</h1>
        <p>{open} open</p>
        <form onSubmit={add}>
            <input placeholder="Assignment" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Due (YYYY-MM-DD)" value={due}
                onChange={lambda (e: ChangeEvent) { due = e.target.value; }}/>
            <button type="submit">Add assignment</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(a)}>
                    {a.title} {a.due}
                    {a.done and " (done)"}
                    {(not a.done) and <button onClick={lambda { finish(jid(a)); }}>Done</button>}
                </li>
                for a in items
            ]}
        </ul>
    </div>
}
