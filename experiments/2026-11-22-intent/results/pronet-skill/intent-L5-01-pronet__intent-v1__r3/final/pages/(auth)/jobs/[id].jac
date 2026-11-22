import from "@jac/runtime" { Link, useParams }
import from store.jobs { JobOpening, get_job }
import from store.people { Person, list_people }
import from store.ai { FitRating, rate_person_for_job }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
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
        people = await list_people();
    }

    async def rate(e: FormEvent) {
        e.preventDefault();
        if not selected {
            return;
        }
        rating_loading = True;
        rateError = "";
        result: FitRating | None = None;
        result = await rate_person_for_job(selected, jobId);
        rating_loading = False;
        if result is None {
            rateError = "Could not rate";
            return;
        }
        rating = result;
    }

    <div>
        <Link to="/">Back to network</Link>
        {job is None and <p>Job not found.</p>}
        {job is not None and <div>
            <h1>{job.title}</h1>
            <p>{job.company}</p>
            <p>{job.description}</p>

            <section>
                <h2>Rate a person's fit</h2>
                <form onSubmit={rate}>
                    <select value={selected}
                        onChange={lambda (e: ChangeEvent) { selected = e.target.value; }}>
                        <option value="">Choose a person</option>
                        {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
                    </select>
                    <button type="submit" disabled={rating_loading}>{"Rating..." if rating_loading else "Rate fit"}</button>
                </form>
                {rateError and <p>{rateError}</p>}
                {rating is not None and <div>
                    <p>Score: {rating.score} / 100</p>
                    <p>{rating.reasoning}</p>
                </div>}
            </section>
        </div>}
    </div>
}
