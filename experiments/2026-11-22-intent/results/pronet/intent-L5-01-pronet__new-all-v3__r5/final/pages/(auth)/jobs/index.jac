import from network { Person, Job, list_people, add_job, list_jobs }
import from ai { FitRating, rate_fit }

def JobCard(job: Job, people: list[Person]) -> JsxElement {
    has personId: str = "",
        rating: FitRating | None = None,
        loading: bool = False,
        error: str = "";

    async def rate {
        if not personId {
            error = "Pick a person first";
            return;
        }
        error = "";
        loading = True;
        result: FitRating | None = None;
        result = await rate_fit(personId, jid(job));
        loading = False;
        if result is None {
            error = "Could not rate fit";
            return;
        }
        rating = result;
    }

    <div className="job-card">
        <h3>{job.title}{job.company and " — " + job.company}</h3>
        {job.description and <p>{job.description}</p>}
        {len(job.skills) > 0 and <p>Needs: {", ".join(job.skills)}</p>}
        <select value={personId} onChange={lambda (e: ChangeEvent) { personId = e.target.value; rating = None; }}>
            <option value="">Rate fit for...</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
        </select>
        <button type="button" onClick={lambda { rate(); }} disabled={loading}>{"Rating..." if loading else "Rate fit"}</button>
        {error and <p className="error">{error}</p>}
        {rating and <div className="rating">
            <p>Fit score: {rating.score}/100</p>
            <p>{rating.reasoning}</p>
        </div>}
    </div>
}

def:pub JobsPage -> JsxPage {
    has jobs: list[Job] = [],
        people: list[Person] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        skillsCsv: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
        people = await list_people();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: Job | None = None;
        made = await add_job(title, company, description, skillsCsv);
        if made is None {
            error = "Job title is required";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        skillsCsv = "";
        await load();
    }

    <div>
        <h1>Job openings</h1>
        <form onSubmit={submit}>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Description" value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <input placeholder="Required skills (comma separated)" value={skillsCsv}
                onChange={lambda (e: ChangeEvent) { skillsCsv = e.target.value; }}/>
            <button type="submit">Add job</button>
        </form>
        {error and <p className="error">{error}</p>}

        {len(jobs) == 0 and <p>No job openings yet.</p>}
        <div className="job-list">
            {[<JobCard key={jid(j)} job={j} people={people}/> for j in jobs]}
        </div>
    </div>
}
