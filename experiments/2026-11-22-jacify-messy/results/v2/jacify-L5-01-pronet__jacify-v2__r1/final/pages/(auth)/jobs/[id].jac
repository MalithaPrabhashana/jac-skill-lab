import from "@jac/runtime" { Link, useParams }
import from store { PersonSummary, list_people }
import from openings { JobView, get_job }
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

    async def findByName(wanted: str) -> PersonSummary | None {
        all: list[PersonSummary] = [];
        all = await list_people();
        key = wanted.strip().lower();
        for p in all {
            if p.name.lower() == key {
                return p;
            }
        }
        return None;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        person: PersonSummary | None = None;
        person = await findByName(candidate);
        if person is None {
            fit = None;
            fitError = "No such person";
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
        <form onSubmit={submit}>
            <input placeholder="Candidate" value={candidate}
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
