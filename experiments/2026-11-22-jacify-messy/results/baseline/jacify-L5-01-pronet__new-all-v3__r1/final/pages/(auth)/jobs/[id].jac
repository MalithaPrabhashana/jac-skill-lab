import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        fitError: str = "",
        fit: Fit | None = None;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        people = await list_people();
        wanted = candidate.strip().lower();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                target = p;
            }
        }
        if target is None {
            fitError = "No such person";
            fit = None;
            return;
        }
        fitError = "";
        fit = await job_fit(jobId, target.id);
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job is not None else ""}</h1>
        <p>{job.company if job is not None else ""}</p>
        <p>{job.description if job is not None else ""}</p>
        <form onSubmit={checkFit}>
            <input value={candidate} placeholder="Candidate"
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {fitError and <p>{fitError}</p>}
        {fit and <div>
            <p>{"Score: " + str(fit.score)}</p>
            <ul>
                {[<li key={i}>{fit.reasons[i]}</li> for i in range(len(fit.reasons))]}
            </ul>
        </div>}
    </div>
}
