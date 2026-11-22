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
        fit = None;
        fitError = "";
    }

    async def checkFitSubmit(e: FormEvent) {
        e.preventDefault();
        all: list[PersonSummary] = await list_people();
        wanted = candidate.strip().lower();
        target: PersonSummary | None = None;
        for p in all {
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

    jobTitle: str = "";
    jobCompany: str = "";
    jobDescription: str = "";
    if job is not None {
        jobTitle = job.title;
        jobCompany = job.company;
        jobDescription = job.description;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{jobTitle}</h1>
        <p>{jobCompany}</p>
        <p>{jobDescription}</p>
        <form onSubmit={checkFitSubmit}>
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
