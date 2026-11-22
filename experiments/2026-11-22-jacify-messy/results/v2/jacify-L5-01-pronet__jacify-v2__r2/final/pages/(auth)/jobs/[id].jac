import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        fit: Fit | None = None,
        fitError: str = "";

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry {
        job = None;
        fit = None;
        fitError = "";
        load();
    }

    async def load {
        job = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = [];
        people = await list_people();
        wanted = candidate.strip().lower();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                target = p;
                break;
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
        <h1>{job.title if job else ""}</h1>
        <p>{job.company if job else ""}</p>
        <p>{job.description if job else ""}</p>
        <form onSubmit={checkFit}>
            <input placeholder="Candidate" value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {fitError and <p>{fitError}</p>}
        {fit and <div>
            <p>{"Score: " + str(fit.score)}</p>
            <ul>
                {[<li key={r}>{r}</li> for r in fit.reasons]}
            </ul>
        </div>}
    </div>
}
