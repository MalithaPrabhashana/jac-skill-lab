import from server.models { Person }
import from server.network { Job, list_jobs, add_job, list_people }
import from server.ai { rate_person_for_job, FitRating }

def:pub JobsPage -> JsxPage {
    has jobs: list[Job] = [],
        people: list[Person] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        skills: str = "",
        error: str = "",
        selectedPerson: str = "",
        ratingFor: str = "",
        ratingScore: int = -1,
        ratingReasoning: str = "",
        ratingError: str = "";

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
        people = await list_people();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        skill_list: list[str] = [s.strip() for s in skills.split(",") if s.strip()];
        made: Job | None = None;
        made = await add_job(title=title, company=company, description=description, skills=skill_list);
        if made is None {
            error = "Title and company are required";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        skills = "";
        await load();
    }

    async def rate(jobId: str) {
        if not selectedPerson {
            ratingFor = jobId;
            ratingError = "Pick a person first";
            ratingScore = -1;
            return;
        }
        ratingFor = jobId;
        ratingError = "";
        ratingScore = -1;
        result: FitRating | None = None;
        result = await rate_person_for_job(person_id=selectedPerson, job_id=jobId);
        if result is None {
            ratingError = "Could not rate right now";
            return;
        }
        ratingScore = result.score;
        ratingReasoning = result.reasoning;
    }

    <div>
        <h1>Job openings</h1>
        <form onSubmit={submit} className="card">
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <textarea placeholder="Description" value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <input placeholder="Required skills (comma separated)" value={skills}
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
            <button type="submit">Add job</button>
        </form>
        {error and <p className="error">{error}</p>}

        <h2>Rate a person's fit</h2>
        <select value={selectedPerson} onChange={lambda (e: ChangeEvent) { selectedPerson = e.target.value; }}>
            <option value="">Choose a person</option>
            {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in people]}
        </select>

        <ul className="job-list">
            {[
                <li key={jid(j)} className="card">
                    <h3>{j.title} · {j.company}</h3>
                    <p>{j.description}</p>
                    <p>Skills wanted: {", ".join(j.skills)}</p>
                    <button onClick={lambda { rate(jid(j)); }}>Rate fit</button>
                    {ratingFor == jid(j) and ratingError and <p className="error">{ratingError}</p>}
                    {ratingFor == jid(j) and ratingScore >= 0 and <p>Score: {ratingScore}/100 — {ratingReasoning}</p>}
                </li>
                for j in jobs
            ]}
        </ul>
        {len(jobs) == 0 and <p>No job openings yet.</p>}
    </div>
}
