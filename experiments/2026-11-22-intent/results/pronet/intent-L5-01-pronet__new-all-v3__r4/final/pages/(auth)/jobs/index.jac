import from models { Job, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[Job] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        skillsText: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: Job | None = None;
        made = await add_job(title, company, description, skills);
        if made is None {
            error = "Title is required.";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        skillsText = "";
        showForm = False;
        await load();
    }

    <div>
        <div className="card">
            <div className="row-flex row-between">
                <h2>Job openings</h2>
                <button className="btn" onClick={lambda { showForm = not showForm; }}>
                    {"Cancel" if showForm else "+ Add job"}
                </button>
            </div>
            {showForm and <form onSubmit={submit}>
                <label>Title</label>
                <input placeholder="Staff Software Engineer" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <label>Company</label>
                <input placeholder="Acme Corp" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <label>Description</label>
                <textarea rows={3} placeholder="What the role involves..." value={description}
                    onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
                <label>Required skills (comma separated)</label>
                <input placeholder="Python, Distributed Systems" value={skillsText}
                    onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                {error and <p className="error">{error}</p>}
                <button type="submit" className="btn">Save job</button>
            </form>}
        </div>
        {len(jobs) == 0 and <div className="card"><p className="muted">No job openings yet. Add one above.</p></div>}
        {[
            <div className="card" key={jid(j)}>
                <h3 style={{"marginBottom": "2px"}}>{j.title}</h3>
                <div className="muted">{j.company}</div>
                {j.description and <p>{j.description}</p>}
                <div>
                    {[<span className="pill" key={s}>{s}</span> for s in j.skills]}
                </div>
            </div>
            for j in jobs
        ]}
    </div>
}
