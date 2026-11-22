import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from components.fitPanel { FitPanel }

def:pub JobPage -> JsxPage {
    params = useParams();
    jobId: str = params["id"];

    has job: JobView | None = None;

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job else ""}</h1>
        <p>{job.company if job else ""}</p>
        <p>{job.description if job else ""}</p>
        <FitPanel jobId={jobId}/>
    </div>
}
