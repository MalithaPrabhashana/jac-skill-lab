import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobDetailPage -> JsxPage {
    params = useParams();
    jobId: str = params["id"];

    has view: JobView | None = None,
        candidate: str = "",
        error: str = "",
        fit: Fit | None = None;

    can with [jobId] entry { load(); }

    async def load {
        view = await get_job(jobId);
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        all = await list_people();
        nm = candidate.strip().lower();
        target: PersonSummary | None = None;
        for p in all {
            if p.name.lower() == nm {
                target = p;
                break;
            }
        }
        if target is None {
            error = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(jobId, target.id);
        if result is None {
            error = "No such person";
            fit = None;
            return;
        }
        error = "";
        fit = result;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        {view and
            <div>
                <h1>{view.title}</h1>
                <p>{view.company}</p>
                <p>{view.description}</p>
            </div>
        }
        <form onSubmit={checkFit}>
            <input placeholder="Candidate" value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {error and <p>{error}</p>}
        {fit and
            <div>
                <p>Score: {fit.score}</p>
                <ul>
                    {[
                        <li key={str(i)}>{fit.reasons[i]}</li>
                        for i in range(len(fit.reasons))
                    ]}
                </ul>
            </div>
        }
    </div>
}
