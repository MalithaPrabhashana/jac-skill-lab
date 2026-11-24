import from "@jac/runtime" { Link, useParams }
import from models.jobs { JobOpening, FitRating, get_job, rate_fit }
import from models.person { Person, list_people }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
        people: list[Person] = [],
        selectedPerson: str = "",
        rating: FitRating | None = None,
        rateError: str = "",
        ratingLoading: bool = False;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        job = await get_job(jobId);
        people = await list_people();
        rating = None;
    }

    async def doRate(e: FormEvent) {
        e.preventDefault();
        if not selectedPerson { return; }
        ratingLoading = True;
        result: FitRating | None = None;
        result = await rate_fit(selectedPerson, jobId);
        ratingLoading = False;
        if result is None {
            rateError = "Could not rate fit";
            return;
        }
        rateError = "";
        rating = result;
    }

    <div>
        <Link to="/">Home</Link>
        {job and <div>
            <h1>{job.title}</h1>
            <p>{job.company}</p>
            <p>{job.description}</p>
            <p>Skills: {", ".join(job.skills)}</p>

            <section>
                <h2>Rate a candidate's fit</h2>
                <form onSubmit={doRate}>
                    <select value={selectedPerson}
                        onChange={lambda (e: ChangeEvent) { selectedPerson = e.target.value; }}>
                        <option value="">Choose a person</option>
                        {[
                            <option key={jid(p)} value={jid(p)}>{p.name}</option>
                            for p in people
                        ]}
                    </select>
                    <button type="submit" disabled={ratingLoading}>
                        {"Rating..." if ratingLoading else "Rate fit"}
                    </button>
                </form>
                {rateError and <p>{rateError}</p>}
                {rating and <div>
                    <p>Score: {rating.score}/100</p>
                    <p>{rating.rationale}</p>
                </div>}
            </section>
        </div>}
    </div>
}
