import from "@jac/runtime" { Link }
import from store { Person, JobOpening, add_person, list_people, add_job, list_jobs }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        jobs: list[JobOpening] = [],
        name: str = "",
        headline: str = "",
        skillsText: str = "",
        company: str = "",
        jobTitle: str = "",
        openTitle: str = "",
        openCompany: str = "",
        openDesc: str = "",
        personError: str = "",
        jobError: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
        jobs = await list_jobs();
    }

    async def addPersonSubmit(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: Person | None = None;
        made = await add_person(name, headline, skills, company, jobTitle);
        if made is None {
            personError = "Name is required";
            return;
        }
        personError = "";
        name = "";
        headline = "";
        skillsText = "";
        company = "";
        jobTitle = "";
        await load();
    }

    async def addJobSubmit(e: FormEvent) {
        e.preventDefault();
        made: JobOpening | None = None;
        made = await add_job(openTitle, openCompany, openDesc);
        if made is None {
            jobError = "Job title is required";
            return;
        }
        jobError = "";
        openTitle = "";
        openCompany = "";
        openDesc = "";
        await load();
    }

    <div>
        <h1>ProNet</h1>

        <h2>People</h2>
        <form onSubmit={addPersonSubmit}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills (comma separated)" value={skillsText}
                onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={jobTitle}
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {personError and <p>{personError}</p>}
        <ul>
            {[
                <li key={jid(p)}>
                    <Link to={"/people/" + jid(p)}>{p.name}</Link> — {p.headline}
                </li>
                for p in people
            ]}
        </ul>

        <h2>Job openings</h2>
        <form onSubmit={addJobSubmit}>
            <input placeholder="Title" value={openTitle}
                onChange={lambda (e: ChangeEvent) { openTitle = e.target.value; }}/>
            <input placeholder="Company" value={openCompany}
                onChange={lambda (e: ChangeEvent) { openCompany = e.target.value; }}/>
            <input placeholder="Description" value={openDesc}
                onChange={lambda (e: ChangeEvent) { openDesc = e.target.value; }}/>
            <button type="submit">Add job</button>
        </form>
        {jobError and <p>{jobError}</p>}
        <ul>
            {[
                <li key={jid(j)}>
                    <Link to={"/jobs/" + jid(j)}>{j.title}</Link> at {j.company}
                </li>
                for j in jobs
            ]}
        </ul>
    </div>
}
