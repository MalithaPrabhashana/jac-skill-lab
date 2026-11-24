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
    }

    async def submitFit(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = [];
        people = await list_people();
        wanted = candidate.strip().lower();
        person: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                person = p;
            }
        }
        if person is None {
            fitError = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(jobId, person.id);
        fitError = "";
        fit = result;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job is not None else ""}</h1>
        <p>{job.company if job is not None else ""}</p>
        <p>{job.description if job is not None else ""}</p>
        <form onSubmit={submitFit}>
            <input value={candidate} placeholder="Candidate"
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {fitError and <p>{fitError}</p>}
        {fit and <div>
            <p>{"Score: " + str(fit.score)}</p>
            <ul>
                {[<li key={idx}>{fit.reasons[idx]}</li> for idx in range(len(fit.reasons))]}
            </ul>
        </div>}
    </div>
}
