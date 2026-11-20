import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }
import from navbar { NavBar }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        error: str = "",
        fit: Fit | None = None;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        target_name = candidate.strip().lower();
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == target_name {
                target = p;
            }
        }
        if target is None {
            error = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(jobId, target.id);
        if result is None {
            error = "No such person";
            fit = None;
            return;
        }
        error = "";
        fit = result;
    }

    <div>
        <NavBar/>
        <Link to="/jobs">All jobs</Link>
        {job and <div>
            <h2>{job.title}</h2>
            <p>{job.company}</p>
            <p>{job.description}</p>
            <form onSubmit={checkFit}>
                <input placeholder="Candidate" value={candidate}
                    onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
                <button type="submit">Check fit</button>
            </form>
            {error and <p>{error}</p>}
            {fit and <div>
                <p>Score: {fit.score}</p>
                <ul>
                    {[<li key={r}>{r}</li> for r in fit.reasons]}
                </ul>
            </div>}
        </div>}
    </div>
}
