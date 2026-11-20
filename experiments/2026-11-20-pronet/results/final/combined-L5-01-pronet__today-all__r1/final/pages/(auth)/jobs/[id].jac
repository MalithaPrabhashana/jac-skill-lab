import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from ai { Fit, job_fit }
import from store { PersonSummary, list_people }

def:pub JobPage -> JsxPage {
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

    async def handle_check -> None {
        people: list[PersonSummary] = [];
        people = await list_people();
        target = candidate.strip().lower();
        matchId: str | None = None;
        for p in people {
            if p.name.lower() == target {
                matchId = p.id;
            }
        }
        if matchId is None {
            fitError = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(jobId, matchId);
        if result is None {
            fitError = "No such person";
            fit = None;
        } else {
            fitError = "";
            fit = result;
        }
    }

    if job is None {
        return <div><Link to="/jobs">All jobs</Link><p>Not found</p></div>;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title}</h1>
        <p>{job.company}</p>
        <p>{job.description}</p>

        <form>
            <input placeholder="Candidate" value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }} />
            <button type="button" onClick={handle_check}>Check fit</button>
        </form>
        {if fitError != "" { <p>{fitError}</p> }}
        {if fit is not None {
            <div>
                <p>Score: {fit.score}</p>
                <ul>
                    {for (i, r) in enumerate(fit.reasons) {
                        <li key={i}>{r}</li>
                    }}
                </ul>
            </div>
        }}
    </div>
}
