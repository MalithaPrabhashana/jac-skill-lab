import from "@jac/runtime" { Link, useParams }
import from store { JobOpening, PersonSummary, get_job, list_people, rate_person_for_job }
import from ai { FitRating }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
        people: list[PersonSummary] = [],
        selectedPerson: str = "",
        rating: FitRating | None = None,
        loading: bool = False,
        notFound: bool = False;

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

    async def rate {
        if not selectedPerson { return; }
        rating = None;
        loading = True;
        rating = await rate_person_for_job(selectedPerson, jobId);
        loading = False;
    }

    <div>
        {notFound and <div>
            <p>No such job opening.</p>
            <Link to="/jobs">Back to jobs</Link>
        </div>}

        {job and <div>
            <Link to="/jobs">Back to jobs</Link>
            <h2>{job.title}</h2>
            <p style={{"color": "#666"}}>{job.company}</p>
            <p>{job.description}</p>

            <h3>Rate a person's fit</h3>
            <div style={{"display": "flex", "gap": "8px", "marginBottom": "16px"}}>
                <select value={selectedPerson} onChange={lambda (e: ChangeEvent) { selectedPerson = e.target.value; }}>
                    <option value="">Choose a person...</option>
                    {[<option key={p.id} value={p.id}>{p.name}</option> for p in people]}
                </select>
                <button onClick={lambda { rate(); }} disabled={not selectedPerson or loading}>
                    {"Rating..." if loading else "Rate fit"}
                </button>
            </div>

            {rating and <div style={{"border": "1px solid #ddd", "borderRadius": "6px", "padding": "12px"}}>
                <strong>Score: {rating.score} / 100</strong>
                <p>{rating.rationale}</p>
            </div>}
        </div>}
    </div>
}
