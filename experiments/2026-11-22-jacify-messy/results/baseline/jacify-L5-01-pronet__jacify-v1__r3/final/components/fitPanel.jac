import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def FitPanel(jobId: str) -> JsxElement {
    has candidate: str = "",
        error: str = "",
        fit: Fit | None = None;

    async def submit(e: FormEvent) {
        e.preventDefault();
        wanted = candidate.strip().lower();
        people: list[PersonSummary] = [];
        people = await list_people();
        found: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                found = p;
            }
        }
        if found is None {
            error = "No such person";
            fit = None;
            return;
        }
        error = "";
        fit = await job_fit(jobId, found.id);
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Candidate" value={candidate}
                onChange={lambda (e: ChangeEvent) { candidate = e.target.value; }}/>
            <button type="submit">Check fit</button>
        </form>
        {error and <p>{error}</p>}
        {fit and <div>
            <p>{"Score: " + str(fit.score)}</p>
            <ul>
                {[<li key={str(idx)}>{fit.reasons[idx]}</li> for idx in range(len(fit.reasons))]}
            </ul>
        </div>}
    </>
}
