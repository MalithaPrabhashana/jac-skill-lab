"""Pronet - /jobs."""

import from "@jac/runtime" { Link }
import from openings { JobSummary, add_job, list_jobs }
import from ....components.NavBar { NavBar }

def:pub JobsPage() -> JsxPage {
    has title: str = "";
    has company: str = "";
    has description: str = "";
    has jobs: list[JobSummary] = [];
    has error: str = "";

    async def load_jobs() {
        result: list[JobSummary] = [];
        result = await list_jobs();
        jobs = result;
    }

    can with entry {
        load_jobs();
    }

    def handle_title(e: ChangeEvent) {
        title = e.target.value;
    }

    def handle_company(e: ChangeEvent) {
        company = e.target.value;
    }

    def handle_description(e: ChangeEvent) {
        description = e.target.value;
    }

    async def handle_add() {
        created: JobSummary | None = None;
        created = await add_job(title, company, description);
        if created is None {
            error = "Could not add job";
        } else {
            error = "";
            title = "";
            company = "";
            description = "";
            await load_jobs();
        }
    }

    <div>
        <NavBar />
        <div>
            <input placeholder="Title" value={title} onChange={handle_title} />
            <input placeholder="Company" value={company} onChange={handle_company} />
            <input placeholder="Description" value={description} onChange={handle_description} />
            <button onClick={handle_add}>Add job</button>
        </div>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={j.id}><Link to={f"/jobs/{j.id}"}>{j.title}</Link></li>
                for j in jobs
            ]}
        </ul>
    </div>
}
