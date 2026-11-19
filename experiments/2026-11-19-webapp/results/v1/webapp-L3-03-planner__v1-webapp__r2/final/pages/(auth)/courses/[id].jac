import from "@jac/runtime" { useParams }
import from ....planner.models { Course, Assignment }
import from ....planner.api { get_course, add_assignment, course_assignments, set_done }

def:pub CoursePage -> JsxPage {
    has course: Course | None = None,
        assignments: list[Assignment] = [],
        title: str = "",
        due: str = "",
        error: str = "";

    params = useParams();
    courseId = params["id"];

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

    openCount = len([a for a in assignments if not a.done]);

    <div>
        <h1>{course and course.name}</h1>
        <p>{openCount} open</p>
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
