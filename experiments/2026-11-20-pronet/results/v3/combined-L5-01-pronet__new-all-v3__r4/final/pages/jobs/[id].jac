import from "@jac/runtime" { Link, useNavigate, useParams, jacIsLoggedIn }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        score: int | None = None,
        reasons: list[str] = [],
        error: str = "";

    params = useParams();
    jobId: str = params["id"];
    nav = useNavigate();

    can with [jobId] entry {
        if not jacIsLoggedIn() { nav("/login"); return; }
        load();
    }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        all_people = await list_people();
        target_lower = candidate.strip().lower();
        found: PersonSummary | None = None;
        for pp in all_people {
            if pp.name.lower() == target_lower { found = pp; }
        }
        if found is None {
            error = "No such person";
            score = None;
            reasons = [];
            return;
        }
        fit: Fit | None = None;
        fit = await job_fit(jobId, found.id);
        if fit is None {
            error = "No such person";
            score = None;
            reasons = [];
            return;
        }
        error = "";
        score = fit.score;
        reasons = fit.reasons;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        {job and <div>
            <h1>{job.title}</h1>
            <p>{job.company}</p>
            <p>{job.description}</p>
        </div>}
        <form onSubmit={checkFit}>
            <input placeholder="Candidate" value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {error and <p>{error}</p>}
        {score is not None and <div>
            <p>Score: {score}</p>
            <ul>
                {[<li key={i}>{reasons[i]}</li> for i in range(len(reasons))]}
            </ul>
        </div>}
    </div>
}
