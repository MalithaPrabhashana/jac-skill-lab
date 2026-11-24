import from "@jac/runtime" { Link }
import from openings { JobSummary, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has title: str = "",
        company: str = "",
        description: str = "",
        error_msg: str = "",
        jobs: list[JobSummary] = [];

    async def load_jobs {
        result: list[JobSummary] = [];
        result = await list_jobs();
        jobs = result;
    }

    can with entry {
        load_jobs();
    }

    async def handle_add {
        summary: JobSummary | None = None;
        summary = await add_job(title, company, description);
        if summary is None {
            error_msg = "Could not add job";
        } else {
            error_msg = "";
            title = "";
            company = "";
            description = "";
            await load_jobs();
        }
    }

    <div>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_add(); }}>
            <input
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                placeholder="Company"
                value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}
            />
            <input
                placeholder="Description"
                value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}
            />
            <button type="submit">Add job</button>
        </form>
        {error_msg and <p>{error_msg}</p>}
        <ul>
            {[
                <li key={j.id}><Link to={f"/jobs/{j.id}"}>{j.title}</Link></li> for j in jobs
            ]}
        </ul>
    </div>
}
