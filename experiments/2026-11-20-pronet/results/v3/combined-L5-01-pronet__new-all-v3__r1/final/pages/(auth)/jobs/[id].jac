import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        fit: Fit | None = None,
        error: str = "";

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == candidate.strip().lower() {
                target = p;
                break;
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
                    {[<li key={idx}>{fit.reasons[idx]}</li> for idx in range(len(fit.reasons))]}
                </ul>
            </div>}
        </div>}
    </div>
}
