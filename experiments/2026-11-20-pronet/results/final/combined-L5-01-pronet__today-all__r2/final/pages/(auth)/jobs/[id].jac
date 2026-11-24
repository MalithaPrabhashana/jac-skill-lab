"""Pronet - /jobs/<id>."""

import from "@jac/runtime" { Link, useParams }
import from openings { JobView, get_job }
import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }
import from ....components.NavBar { NavBar }

def:pub JobPage() -> JsxPage {
    has view: JobView | None = None;
    has candidate: str = "";
    has error: str = "";
    has fit: Fit | None = None;

    params = useParams();
    current_id = params["id"];

    async def load_job() {
        v: JobView | None = None;
        v = await get_job(current_id);
        view = v;
    }

    can with entry {
        load_job();
    }

    def handle_candidate(e: ChangeEvent) {
        candidate = e.target.value;
    }

    async def handle_check_fit() {
        people: list[PersonSummary] = [];
        target: PersonSummary | None = None;
        people = await list_people();
        target_name = candidate.strip().lower();
        for p in people {
            if p.name.lower() == target_name {
                target = p;
            }
        }
        if target is None {
            error = "No such person";
            fit = None;
            return;
        }
        result: Fit | None = None;
        result = await job_fit(current_id, target.id);
        if result is None {
            error = "No such person";
            fit = None;
        } else {
            error = "";
            fit = result;
        }
    }

    if view is None {
        return <div><NavBar /><Link to="/jobs">All jobs</Link></div>;
    }

    <div>
        <NavBar />
        <Link to="/jobs">All jobs</Link>
        <h1>{view.title}</h1>
        <p>{view.company}</p>
        <p>{view.description}</p>

        <div>
            <input placeholder="Candidate" value={candidate} onChange={handle_candidate} />
            <button onClick={handle_check_fit}>Check fit</button>
            {error and <p>{error}</p>}
            {fit and <div>
                <p>Score: {fit.score}</p>
                <ul>
                    {[<li key={idx}>{reason}</li> for (idx, reason) in enumerate(fit.reasons)]}
                </ul>
            </div>}
        </div>
    </div>
}
