import from "@jac/runtime" { Link, useParams }
import from store { PersonSummary, list_people }
import from openings { JobView, get_job }
import from ai { Fit, job_fit }

def:pub JobDetailPage -> JsxPage {
    params = useParams();
    jobId = params["id"];

    has view: JobView | None = None,
        candidate: str = "",
        fitResult: Fit | None = None,
        fitError: str = "";

    can with [jobId] entry {
        loadJob();
    }

    async def loadJob -> None {
        if not jobId {
            return;
        }
        view = await get_job(jobId);
    }

    async def handleCheckFit(e: FormEvent) -> None {
        e.preventDefault();
        if not jobId {
            return;
        }
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == candidate.strip().lower() {
                target = p;
            }
        }
        if target is None {
            fitError = "No such person";
            fitResult = None;
            return;
        }
        fitError = "";
        fitResult = await job_fit(jobId, target.id);
    }

    if view is None {
        return <p>Loading...</p>;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{view.title}</h1>
        <p>{view.company}</p>
        <p>{view.description}</p>

        <form onSubmit={handleCheckFit}>
            <input
                type="text"
                placeholder="Candidate"
                value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}
            />
            <button type="submit">Check fit</button>
        </form>
        {if fitError {
            <p>{fitError}</p>
        }}
        {if fitResult is not None {
            <div>
                <p>Score: {fitResult.score}</p>
                <ul>
                    {for (idx, r) in enumerate(fitResult.reasons) {
                        <li key={idx}>{r}</li>
                    }}
                </ul>
            </div>
        }}
    </div>
}
