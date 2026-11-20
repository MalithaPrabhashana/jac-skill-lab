import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from ai { Fit, job_fit }
import from store { PersonSummary, list_people }

def:pub JobDetailPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        fitError: str = "",
        fit: Fit | None = None;

    params = useParams();
    jobId = params["id"];

    can with entry { loadJob(); }

    async def loadJob {
        job = await get_job(jobId);
    }

    async def handleCheckFit -> None {
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == candidate.lower() {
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

    if job is None {
        return <p>Loading...</p>;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title}</h1>
        <p>{job.company}</p>
        <p>{job.description}</p>
        <form>
            <input
                placeholder="Candidate"
                value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}
            />
            <button type="button" onClick={handleCheckFit}>Check fit</button>
        </form>
        {if fitError { <p>{fitError}</p> }}
        {if fit is not None {
            <div>
                <p>{f"Score: {fit.score}"}</p>
                <ul>
                    {for r in fit.reasons {
                        <li key={r}>{r}</li>
                    }}
                </ul>
            </div>
        }}
    </div>
}
