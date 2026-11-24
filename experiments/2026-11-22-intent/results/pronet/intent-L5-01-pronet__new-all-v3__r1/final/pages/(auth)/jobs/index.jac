import from "@jac/runtime" { Link }
import from server.network { JobOpening, list_jobs, create_job }

def:pub JobsPage -> JsxPage {
    has jobs: list[JobOpening] = [],
        loading: bool = True,
        showForm: bool = False,
        title: str = "",
        company: str = "",
        description: str = "",
        skillsText: str = "";

    can with entry { load(); }

    async def load {
        loading = True;
        jobs = await list_jobs();
        loading = False;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        if title.strip() == "" {
            return;
        }
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip() != ""];
        await create_job(title, company, description, skills);
        title = "";
        company = "";
        description = "";
        skillsText = "";
        showForm = False;
        await load();
    }

    <div style={{"maxWidth": "720px", "display": "grid", "gap": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0"}}>Job openings</h1>
            <button style={{"padding": "6px 14px"}} onClick={lambda { showForm = not showForm; }}>
                {"Cancel" if showForm else "Post a job"}
            </button>
        </div>

        {showForm and <form onSubmit={submit} style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
            <input placeholder="Job title" value={title}
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Company" value={company}
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <textarea placeholder="Description" value={description}
                style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "minHeight": "70px"}}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <input placeholder="Required skills, comma separated" value={skillsText}
                style={{"width": "100%", "padding": "8px", "marginBottom": "12px"}}
                onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
            <button type="submit" style={{"padding": "6px 14px"}}>Create job</button>
        </form>}

        {loading and <p>Loading...</p>}
        {(not loading and len(jobs) == 0) and <p style={{"color": "#888"}}>No job openings yet.</p>}
        <div style={{"display": "grid", "gap": "12px"}}>
            {[
                <Link key={jid(j)} to={"/jobs/" + jid(j)}
                    style={{"display": "block", "border": "1px solid #ddd", "borderRadius": "10px", "padding": "14px", "textDecoration": "none", "color": "inherit"}}>
                    <div style={{"fontWeight": "bold"}}>{j.title}</div>
                    <div style={{"color": "#555"}}>{j.company}</div>
                </Link>
                for j in jobs
            ]}
        </div>
    </div>
}
