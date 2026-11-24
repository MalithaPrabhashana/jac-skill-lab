import from "@jac/runtime" { Link, useNavigate, jacIsLoggedIn }
import from openings { JobSummary, list_jobs, add_job }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobSummary] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        error: str = "";

    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    can with entry {
        if not loggedIn {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        jobs = await list_jobs();
    }

    async def addJob(e: FormEvent) {
        e.preventDefault();
        made: JobSummary | None = None;
        made = await add_job(title, company, description);
        if made is None {
            error = "Could not add job";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        await load();
    }

    <div>
        {loggedIn and
            <div>
                <form onSubmit={addJob}>
                    <input placeholder="Title" value={title}
                        onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                    <input placeholder="Company" value={company}
                        onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                    <input placeholder="Description" value={description}
                        onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
                    <button type="submit">Add job</button>
                </form>
                {error and <p>{error}</p>}
                <ul>
                    {[
                        <li key={j.id}><Link to={"/jobs/" + j.id}>{j.title}</Link></li>
                        for j in jobs
                    ]}
                </ul>
            </div>
        }
    </div>
}
