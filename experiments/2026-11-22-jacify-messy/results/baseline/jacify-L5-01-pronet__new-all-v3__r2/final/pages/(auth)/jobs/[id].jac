import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from components.fit_panel { FitPanel }

def:pub JobPage -> JsxPage {
    has job: JobView | None = None;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
    }

    title = job.title if job else "";
    company = job.company if job else "";
    description = job.description if job else "";

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{title}</h1>
        <p>{company}</p>
        <p>{description}</p>
        <FitPanel jobId={jobId}/>
    </div>
}
