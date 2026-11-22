import from "@jac/runtime" { Link, useParams }
import from server.network { JobOpening, Person, get_job, list_people, my_person }
import from server.ai { FitRating, rate_fit }

def:pub JobPage -> JsxPage {
    has job: JobOpening | None = None,
        people: list[Person] = [],
        selectedId: str = "",
        rating: FitRating | None = None,
        rating_for: str = "",
        loading: bool = True,
        rating_loading: bool = False;

    params = useParams();
    jobId: str = params["id"];

    can with [jobId] entry { load(); }

    async def load {
        loading = True;
        rating = None;
        job = await get_job(jobId);
        people = await list_people();
        me = await my_person();
        if me is not None {
            selectedId = jid(me);
        } elif len(people) > 0 {
            selectedId = jid(people[0]);
        }
        loading = False;
    }

    async def doRate {
        if selectedId == "" {
            return;
        }
        rating_loading = True;
        rating = await rate_fit(selectedId, jobId);
        rating_for = selectedId;
        rating_loading = False;
    }

    <div style={{"maxWidth": "640px", "display": "grid", "gap": "20px"}}>
        <Link to="/jobs">Back to jobs</Link>
        {loading and <p>Loading...</p>}
        {(not loading and job is None) and <p>Job not found.</p>}
        {(not loading and job is not None) and <div>
            <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px", "marginBottom": "20px"}}>
                <h1 style={{"margin": "0 0 4px 0"}}>{job.title}</h1>
                <div style={{"color": "#555", "marginBottom": "10px"}}>{job.company}</div>
                <p>{job.description}</p>
                <div>
                    {[<span key={s} style={{"display": "inline-block", "background": "#eef", "borderRadius": "6px", "padding": "2px 8px", "marginRight": "6px", "fontSize": "0.85em"}}>{s}</span> for s in job.skills]}
                </div>
            </div>

            <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                <h2 style={{"marginTop": "0"}}>AI fit rating</h2>
                <select value={selectedId} style={{"padding": "8px", "marginRight": "8px"}}
                    onChange={lambda (e: ChangeEvent) { selectedId = e.target.value; }}>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
                </select>
                <button style={{"padding": "8px 16px"}} onClick={lambda { doRate(); }} disabled={rating_loading}>
                    {"Rating..." if rating_loading else "Rate fit"}
                </button>
                {(rating is not None and rating_for == selectedId) and <div style={{"marginTop": "16px"}}>
                    <div style={{"fontSize": "1.6em", "fontWeight": "bold"}}>{rating.score}/100</div>
                    <p>{rating.rationale}</p>
                </div>}
            </div>
        </div>}
    </div>
}
