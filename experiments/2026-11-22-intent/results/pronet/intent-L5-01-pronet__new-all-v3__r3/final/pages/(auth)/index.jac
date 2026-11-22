import from "@jac/runtime" { Link }
import from models.person { Person, add_person, list_people }
import from models.jobs { JobOpening, add_job, list_jobs }
import from models.ai { ask_about_network }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        jobs: list[JobOpening] = [],
        name: str = "",
        headline: str = "",
        skillsText: str = "",
        personError: str = "",
        jobTitle: str = "",
        jobCompany: str = "",
        jobDescription: str = "",
        jobSkillsText: str = "",
        jobError: str = "",
        question: str = "",
        answer: str = "",
        asking: bool = False;

    can with entry { load(); }

    async def load {
        people = await list_people();
        jobs = await list_jobs();
    }

    async def addPersonSubmit(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: Person | None = None;
        made = await add_person(name, headline, skills);
        if made is None {
            personError = "Name is required";
            return;
        }
        personError = "";
        name = "";
        headline = "";
        skillsText = "";
        await load();
    }

    async def addJobSubmit(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in jobSkillsText.split(",") if s.strip()];
        made: JobOpening | None = None;
        made = await add_job(jobTitle, jobCompany, jobDescription, skills);
        if made is None {
            jobError = "Title is required";
            return;
        }
        jobError = "";
        jobTitle = "";
        jobCompany = "";
        jobDescription = "";
        jobSkillsText = "";
        await load();
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        if not question.strip() { return; }
        asking = True;
        answer = await ask_about_network(question);
        asking = False;
    }

    <div>
        <h1>ProNet</h1>

        <section>
            <h2>People</h2>
            <ul>
                {[
                    <li key={jid(p)}>
                        <Link to={"/people/" + jid(p)}>{p.name}</Link> - {p.headline}
                    </li>
                    for p in people
                ]}
            </ul>
            <form onSubmit={addPersonSubmit}>
                <input placeholder="Name" value={name}
                    onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                <input placeholder="Headline" value={headline}
                    onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                <input placeholder="Skills (comma separated)" value={skillsText}
                    onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                <button type="submit">Add person</button>
            </form>
            {personError and <p>{personError}</p>}
        </section>

        <section>
            <h2>Job openings</h2>
            <ul>
                {[
                    <li key={jid(j)}>
                        <Link to={"/jobs/" + jid(j)}>{j.title}</Link> at {j.company}
                    </li>
                    for j in jobs
                ]}
            </ul>
            <form onSubmit={addJobSubmit}>
                <input placeholder="Title" value={jobTitle}
                    onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
                <input placeholder="Company" value={jobCompany}
                    onChange={lambda (e: ChangeEvent) { jobCompany = e.target.value; }}/>
                <input placeholder="Description" value={jobDescription}
                    onChange={lambda (e: ChangeEvent) { jobDescription = e.target.value; }}/>
                <input placeholder="Required skills (comma separated)" value={jobSkillsText}
                    onChange={lambda (e: ChangeEvent) { jobSkillsText = e.target.value; }}/>
                <button type="submit">Add job opening</button>
            </form>
            {jobError and <p>{jobError}</p>}
        </section>

        <section>
            <h2>Ask about your network</h2>
            <form onSubmit={ask}>
                <input placeholder="Ask a question..." value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
                <button type="submit" disabled={asking}>{"Asking..." if asking else "Ask"}</button>
            </form>
            {answer and <p>{answer}</p>}
        </section>
    </div>
}
