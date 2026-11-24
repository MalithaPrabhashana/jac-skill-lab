import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub JobDetailPage -> JsxPage {
    has job: JobView | None = None,
        candidate_name: str = "",
        error_msg: str = "",
        fit: Fit | None = None;

    params = useParams();
    job_id = params["id"];

    async def load_job {
        j: JobView | None = None;
        j = await get_job(job_id);
        job = j;
    }

    can with entry {
        load_job();
    }

    async def handle_check_fit {
        lowered = candidate_name.strip().lower();
        people: list[PersonSummary] = [];
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == lowered {
                target = p;
            }
        }
        if target is None {
            error_msg = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(job_id, target.id);
        if result is None {
            error_msg = "No such person";
            fit = None;
            return;
        }
        error_msg = "";
        fit = result;
    }

    if job is None {
        return <div><Link to="/jobs">All jobs</Link></div>;
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title}</h1>
        <p>{job.company}</p>
        <p>{job.description}</p>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_check_fit(); }}>
            <input
                placeholder="Candidate"
                value={candidate_name}
                onChange={lambda (e: ChangeEvent) { candidate_name = e.target.value; }}
            />
            <button type="submit">Check fit</button>
        </form>
        {error_msg and <p>{error_msg}</p>}
        {fit and (
            <div>
                <p>Score: {fit.score}</p>
                <ul>
                    {[
                        <li key={i}>{r}</li> for (i, r) in enumerate(fit.reasons)
                    ]}
                </ul>
            </div>
        )}
    </div>
}
