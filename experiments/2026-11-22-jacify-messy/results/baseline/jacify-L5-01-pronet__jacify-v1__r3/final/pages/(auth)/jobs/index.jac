import from "@jac/runtime" { Link }
import from openings { JobSummary, list_jobs }
import from components.jobForm { JobForm }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobSummary] = [];

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
    }

    <div>
        <h1>Jobs</h1>
        <JobForm onAdded={lambda { load(); }}/>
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
