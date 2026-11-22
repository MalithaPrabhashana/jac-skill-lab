import from "@jac/runtime" { Link }
import from store { JobOpening, add_job, list_jobs }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobOpening] = [],
        title: str = "",
        company: str = "",
        description: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        jobs = await list_jobs();
    }

    async def addJob(e: FormEvent) {
        e.preventDefault();
        made: JobOpening | None = None;
        made = await add_job(title, company, description);
        if made is None {
            error = "Title is required";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        await load();
    }

    <div>
        <h2>Job openings</h2>
        <form onSubmit={addJob} style={{"display": "flex", "flexDirection": "column", "gap": "8px", "maxWidth": "420px", "marginBottom": "24px"}}>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <textarea placeholder="Description / requirements" value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <button type="submit">Add job opening</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>

        {len(jobs) == 0 and <p>No job openings yet.</p>}
        <ul style={{"listStyle": "none", "padding": 0}}>
            {[
                <li key={jid(j)} style={{"border": "1px solid #ddd", "borderRadius": "6px", "padding": "10px", "marginBottom": "8px"}}>
                    <Link to={"/jobs/" + jid(j)}><strong>{j.title}</strong></Link>
                    <div style={{"color": "#666"}}>{j.company}</div>
                </li>
                for j in jobs
            ]}
        </ul>
    </div>
}
