import from "@jac/runtime" { Link }
import from openings { JobSummary, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobSummary] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        addError: str = "";

    can with entry {
        loadJobs();
    }

    async def loadJobs {
        jobs = await list_jobs();
    }

    async def handleAdd(e: FormEvent) -> None {
        e.preventDefault();
        result = await add_job(title, company, description);
        if result is None {
            addError = "Could not add job";
            return;
        }
        addError = "";
        title = "";
        company = "";
        description = "";
        await loadJobs();
    }

    <div>
        <form onSubmit={handleAdd}>
            <input
                type="text"
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                type="text"
                placeholder="Company"
                value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}
            />
            <input
                type="text"
                placeholder="Description"
                value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}
            />
            <button type="submit">Add job</button>
        </form>
        {if addError {
            <p>{addError}</p>
        }}
        <ul>
            {for j in jobs {
                <li key={j.id}>
                    <Link to={f"/jobs/{j.id}"}>{j.title}</Link>
                </li>
            }}
        </ul>
    </div>
}
