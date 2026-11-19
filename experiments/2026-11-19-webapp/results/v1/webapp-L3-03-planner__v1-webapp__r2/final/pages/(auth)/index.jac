import from "@jac/runtime" { Link }
import from ...planner.models { Course }
import from ...planner.api { add_course, list_courses }

def:pub CoursesPage -> JsxPage {
    has courses: list[Course] = [],
        name: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        courses = await list_courses();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: Course | None = None;
        made = await add_course(name);
        if made is None {
            error = "Course not added";
            return;
        }
        error = "";
        name = "";
        await load();
    }

    <div>
        <p>{len(courses)} courses</p>
        <form onSubmit={add}>
            <input placeholder="Course name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <button type="submit">Add course</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(c)}>
                    <Link to={"/courses/" + jid(c)}>{c.name}</Link>
                </li>
                for c in courses
            ]}
        </ul>
    </div>
}
