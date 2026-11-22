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

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
        fit = None;
        fitError = "";
    }

    async def findByName(name: str) -> PersonSummary | None {
        wanted = name.strip().lower();
        all: list[PersonSummary] = [];
        all = await list_people();
        for p in all {
            if p.name.lower() == wanted {
                return p;
            }
        }
        return None;
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        person: PersonSummary | None = None;
        person = await findByName(candidate);
        if person is None {
            fitError = "No such person";
            fit = None;
            return;
        }
        fitError = "";
        fit = await job_fit(jobId, person.id);
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job else ""}</h1>
        <p>{job.company if job else ""}</p>
        <p>{job.description if job else ""}</p>
        <form onSubmit={checkFit}>
            <input value={candidate} placeholder="Candidate"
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
