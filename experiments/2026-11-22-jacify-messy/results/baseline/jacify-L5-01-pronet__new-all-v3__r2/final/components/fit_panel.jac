import from store { PersonSummary, list_people }
import from ai { Fit, job_fit }

def:pub FitPanel(jobId: str) -> JsxElement {
    has candidate: str = "",
        fit: Fit | None = None,
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        wanted = candidate.strip().lower();
        all: list[PersonSummary] = [];
        all = await list_people();
        found: PersonSummary | None = None;
        for p in all {
            if p.name.lower() == wanted {
                found = p;
                break;
            }
        }
        if found is None {
            fit = None;
            error = "No such person";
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
                {[<li key={str(i)}>{r}</li> for (i, r) in enumerate(fit.reasons)]}
            </ul>
        </div>}
    </>
}
