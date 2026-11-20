import from "@jac/runtime" { Link }
import from openings { JobSummary, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobSummary] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        addError: str = "";

    can with entry { loadJobs(); }

    async def loadJobs {
        jobs = await list_jobs();
    }

    async def handleAdd {
        result = await add_job(title, company, description);
        if result is None {
            addError = "Could not add job";
        } else {
            addError = "";
            title = "";
            company = "";
            description = "";
            await loadJobs();
        }
    }

    <div>
        <form>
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
            <button type="button" onClick={handleAdd}>Add job</button>
        </form>
        {if addError { <p>{addError}</p> }}
        <ul>
            {for j in jobs {
                <li key={j.id}><Link to={f"/jobs/{j.id}"}>{j.title}</Link></li>
            }}
        </ul>
    </div>
}
