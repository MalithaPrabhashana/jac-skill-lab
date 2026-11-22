import from "@jac/runtime" { Link }
import from openings { JobSummary, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobSummary] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        addError: str = "";

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
    }

    async def addJob(e: FormEvent) {
        e.preventDefault();
        made: JobSummary | None = None;
        made = await add_job(title, company, description);
        if made is None {
            addError = "Could not add job";
            return;
        }
        addError = "";
        title = "";
        company = "";
        description = "";
        await load();
    }

    <div>
        <h1>Jobs</h1>
        <form onSubmit={addJob}>
            <input value={title} placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input value={company} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input value={description} placeholder="Description"
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <button type="submit">Add job</button>
        </form>
        {addError and <p>{addError}</p>}
        <ul>
            {[
                <li key={j.id}>
                    <Link to={"/jobs/" + j.id}>{j.title}</Link>
                </li>
                for j in jobs
            ]}
        </ul>
    </div>
}
