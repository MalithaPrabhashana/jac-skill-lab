import from "@jac/runtime" { Link, useParams }
import from store { PersonSummary, list_people }
import from openings { JobView, get_job }
import from ai { Fit, job_fit }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None,
        candidate: str = "",
        fit: Fit | None = None,
        error: str = "";

    params = useParams();
    job_id: str = params["id"];

    can with [job_id] entry {
        fit = None;
        error = "";
        load();
    }

    async def load {
        job = await get_job(job_id);
    }

    async def check(e: FormEvent) {
        e.preventDefault();
        all: list[PersonSummary] = [];
        all = await list_people();
        hits = [p for p in all if p.name.lower() == candidate.strip().lower()];
        if not hits {
            fit = None;
            error = "No such person";
            return;
        }
        error = "";
        fit = await job_fit(job_id, hits[0].id);
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job else ""}</h1>
        <p>{job.company if job else ""}</p>
        <p>{job.description if job else ""}</p>
        <form onSubmit={check}>
            <input value={candidate} placeholder="Candidate"
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }} />
            <button type="submit">Check fit</button>
        </form>
        {<p>{error}</p> if error else None}
        {<div>
            <p>{f"Score: {fit.score}"}</p>
            <ul>{[<li key={i}>{r}</li> for (i, r) in enumerate(fit.reasons)]}</ul>
        </div> if fit else None}
    </div>
}
