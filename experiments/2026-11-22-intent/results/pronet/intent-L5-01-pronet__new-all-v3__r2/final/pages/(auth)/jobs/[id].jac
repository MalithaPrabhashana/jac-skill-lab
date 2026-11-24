import from "@jac/runtime" { Link, useParams }
import from network { JobOpening, Person, FitRating, get_job, list_people, rate_person_for_job }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
        people: list[Person] = [],
        selected: str = "",
        rating: FitRating | None = None,
        loading: bool = False;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
        people = await list_people();
    }

    async def rate {
        if not selected { return; }
        loading = True;
        rating = None;
        result: FitRating | None = None;
        result = await rate_person_for_job(selected, jobId);
        rating = result;
        loading = False;
    }

    <div>
        <Link to="/jobs">Back to jobs</Link>
        {job and <div>
            <h1>{job.title}</h1>
            <p>{job.company}</p>
            <p>{job.description}</p>

            <h2>Rate a candidate</h2>
            <select value={selected} onChange={lambda (e: ChangeEvent) { selected = e.target.value; }}>
                <option value="">Select a person</option>
                {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
            </select>
            <button onClick={lambda { rate(); }}>Rate fit</button>
            {loading and <p>Rating...</p>}
            {rating and <div>
                <p>Score: {rating.score} / 100</p>
                <p>{rating.reasoning}</p>
            </div>}
        </div>}
    </div>
}
