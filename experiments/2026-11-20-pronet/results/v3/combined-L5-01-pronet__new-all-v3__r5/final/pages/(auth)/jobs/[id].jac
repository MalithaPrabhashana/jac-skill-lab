import from "@jac/runtime" { Link, useParams, useNavigate, jacIsLoggedIn }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        error: str = "",
        fit: Fit | None = None;

    params = useParams();
    jobId: str = params["id"];
    nav = useNavigate();

    can with [jobId] entry {
        if not jacIsLoggedIn() {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        all_people = await list_people();
        target: PersonSummary | None = None;
        for p in all_people {
            if p.name.lower() == candidate.strip().lower() {
                target = p;
            }
        }
        if target is None {
            error = "No such person";
            fit = None;
            return;
        }
        error = "";
        fit = await job_fit(jobId, target.id);
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        {job and <div>
            <h1>{job.title}</h1>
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
                    {[<li key={idx}>{fit.reasons[idx]}</li> for idx in range(len(fit.reasons))]}
                </ul>
            </div>}
        </div>}
    </div>
}
