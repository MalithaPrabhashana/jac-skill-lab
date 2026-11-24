import from "@jac/runtime" { Link, useParams }
import from store { PersonSummary, list_people }
import from openings { JobView, get_job }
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
    }

    async def findPersonByName(name: str) -> PersonSummary | None {
        wanted = name.strip().lower();
        people = await list_people();
        for p in people {
            if p.name.lower() == wanted {
                return p;
            }
        }
        return None;
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        person = await findPersonByName(candidate);
        if person is None {
            fitError = "No such person";
            fit = None;
            return;
        }
        fitError = "";
        fit = await job_fit(jobId, person.id);
    }

    reasonItems: list[JsxElement] = [];
    j = 0;
    if fit is not None {
        for r in fit.reasons {
            reasonItems.append(<li key={j}>{r}</li>);
            j += 1;
        }
    }

    <div>
        <Link to="/jobs">All jobs</Link>
        <h1>{job.title if job else ""}</h1>
        <p>{job.company if job else ""}</p>
        <p>{job.description if job else ""}</p>
        <form onSubmit={checkFit}>
            <input type="text" value={candidate} placeholder="Candidate"
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {fitError and <p>{fitError}</p>}
        {fit and <div>
            <p>{"Score: " + str(fit.score)}</p>
            <ul>
                {reasonItems}
            </ul>
        </div>}
    </div>
}
