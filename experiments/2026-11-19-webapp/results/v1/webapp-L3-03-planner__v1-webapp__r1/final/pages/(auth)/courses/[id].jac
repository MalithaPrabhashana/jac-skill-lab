import from "@jac/runtime" { useParams }
import from planner.api { get_course, course_assignments, add_assignment, set_done }
import from planner.models { Course, Assignment }

def openCount(items: list[Assignment]) -> int {
    n: int = 0;
    for a in items {
        if not a.done { n += 1; }
    }
    return n;
}

def:pub CoursePage -> JsxPage {
    params = useParams();
    courseId = params["id"];

    has course: Course | None = None,
        assignments: list[Assignment] = [],
        title: str = "",
        due: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        course = await get_course(courseId);
        assignments = await course_assignments(courseId);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Assignment | None = None;
        made = await add_assignment(courseId, title, due);
        if made is None {
            error = "Assignment not added";
            return;
        }
        error = "";
        title = "";
        due = "";
        await load();
    }

    async def markDone(id: str) {
        await set_done(id, True);
        await load();
    }

    <div>
        <h2>{course and course.name}</h2>
        <p>{openCount(assignments)} open</p>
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
                    {<span>(done)</span> if a.done else <button onClick={lambda { markDone(jid(a)); }}>Done</button>}
                </li>
                for a in assignments
            ]}
        </ul>
    </div>
}
