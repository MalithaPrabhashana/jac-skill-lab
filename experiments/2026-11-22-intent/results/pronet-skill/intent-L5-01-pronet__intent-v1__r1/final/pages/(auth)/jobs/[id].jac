import from "@jac/runtime" { Link, useParams }
import from store { JobOpening, Person, get_job, list_people }
import from ai { FitRating, rate_fit }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
        notFound: bool = False,
        people: list[Person] = [],
        selected: str = "",
        rating: FitRating | None = None,
        rateError: str = "",
        rating_loading: bool = False;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
        if job is None {
            notFound = True;
            return;
        }
        notFound = False;
        people = await list_people();
    }

    async def checkFit(e: FormEvent) {
        e.preventDefault();
        if not selected {
            return;
        }
        rating = None;
        rateError = "";
        rating_loading = True;
        r: FitRating | None = None;
        r = await rate_fit(selected, jobId);
        rating_loading = False;
        if r is None {
            rateError = "Could not rate fit";
            return;
        }
        rating = r;
    }

    <div>
        <Link to="/">Back to home</Link>
        {notFound and <p>Job not found.</p>}
        {job and <div>
            <h1>{job.title}</h1>
            <p>{job.company}</p>
            <p>{job.description}</p>

            <h2>Rate a person's fit</h2>
            <form onSubmit={checkFit}>
                <select value={selected}
                    onChange={lambda (e: ChangeEvent) { selected = e.target.value; }}>
                    <option value="">Choose a person</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
                </select>
                <button type="submit">Rate fit</button>
            </form>
            {rating_loading and <p>Rating...</p>}
            {rateError and <p>{rateError}</p>}
            {rating and <div>
                <p>Score: {rating.score} / 100</p>
                <p>{rating.reasoning}</p>
            </div>}
        </div>}
    </div>
}
