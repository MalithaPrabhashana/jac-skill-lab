import from "@jac/runtime" { Link }
import from network { JobOpening, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobOpening] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
    }

    async def create(e: FormEvent) {
        e.preventDefault();
        made: JobOpening | None = None;
        made = await add_job(title, company, description);
        if made is None {
            error = "Title is required";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        await load();
    }

    <div>
        <Link to="/">Back to people</Link>
        <h1>Job openings</h1>
        <form onSubmit={create}>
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
                <li key={jid(j)}>
                    <Link to={"/jobs/" + jid(j)}>{j.title}</Link> — {j.company}
                </li>
                for j in jobs
            ]}
        </ul>
    </div>
}
