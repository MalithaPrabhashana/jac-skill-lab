import from "@jac/runtime" { Link }
import from network.models { Person, JobOpening }
import from network.people { add_person, list_people }
import from network.openings { add_job, list_jobs }
import from network.ai { ask_network }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        jobList: list[JobOpening] = [],
        name: str = "",
        headline: str = "",
        skillsCsv: str = "",
        company: str = "",
        title: str = "",
        personError: str = "",
        jobTitle: str = "",
        jobCompany: str = "",
        jobDescription: str = "",
        jobSkillsCsv: str = "",
        jobError: str = "",
        question: str = "",
        answer: str = "",
        asking: bool = False;

    can with entry { load(); }

    async def load {
        people = await list_people();
        jobList = await list_jobs();
    }

    async def addPersonSubmit(e: FormEvent) {
        e.preventDefault();
        made: Person | None = None;
        made = await add_person(name, headline, skillsCsv, company, title);
        if made is None {
            personError = "Enter at least a name.";
            return;
        }
        personError = "";
        name = "";
        headline = "";
        skillsCsv = "";
        company = "";
        title = "";
        await load();
    }

    async def addJobSubmit(e: FormEvent) {
        e.preventDefault();
        made: JobOpening | None = None;
        made = await add_job(jobTitle, jobCompany, jobDescription, jobSkillsCsv);
        if made is None {
            jobError = "Enter at least a job title.";
            return;
        }
        jobError = "";
        jobTitle = "";
        jobCompany = "";
        jobDescription = "";
        jobSkillsCsv = "";
        await load();
    }

    async def askSubmit(e: FormEvent) {
        e.preventDefault();
        if not question.strip() {
            return;
        }
        asking = True;
        answer = "";
        answer = await ask_network(question);
        asking = False;
    }

    <div>
        <h1>ProNet</h1>

        <section>
            <h2>People</h2>
            <ul>
                {[
                    <li key={jid(p)}>
                        <Link to={"/person/" + jid(p)}>{p.name}</Link>
                        {p.headline and " — " + p.headline}
                    </li>
                    for p in people
                ]}
            </ul>
            {not people and <p>No one in your network yet. Add the first person below.</p>}

            <h3>Add a person</h3>
            <form onSubmit={addPersonSubmit}>
                <input placeholder="Name" value={name}
                    onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                <input placeholder="Headline" value={headline}
                    onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                <input placeholder="Skills (comma separated)" value={skillsCsv}
                    onChange={lambda (e: ChangeEvent) { skillsCsv = e.target.value; }}/>
                <input placeholder="Company" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <input placeholder="Job title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <button type="submit">Add person</button>
            </form>
            {personError and <p>{personError}</p>}
        </section>

        <section>
            <h2>Job openings</h2>
            <ul>
                {[
                    <li key={jid(j)}>
                        <strong>{j.title}</strong> at {j.company}
                        {j.skills and " — needs: " + ", ".join(j.skills)}
                    </li>
                    for j in jobList
                ]}
            </ul>
            {not jobList and <p>No job openings yet.</p>}

            <h3>Add a job opening</h3>
            <form onSubmit={addJobSubmit}>
                <input placeholder="Job title" value={jobTitle}
                    onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
                <input placeholder="Company" value={jobCompany}
                    onChange={lambda (e: ChangeEvent) { jobCompany = e.target.value; }}/>
                <input placeholder="Description" value={jobDescription}
                    onChange={lambda (e: ChangeEvent) { jobDescription = e.target.value; }}/>
                <input placeholder="Required skills (comma separated)" value={jobSkillsCsv}
                    onChange={lambda (e: ChangeEvent) { jobSkillsCsv = e.target.value; }}/>
                <button type="submit">Add job</button>
            </form>
            {jobError and <p>{jobError}</p>}
        </section>

        <section>
            <h2>Ask AI about your network</h2>
            <form onSubmit={askSubmit}>
                <input placeholder="Ask a question about your people, connections, posts or jobs"
                    value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
                <button type="submit" disabled={asking}>{"Asking..." if asking else "Ask"}</button>
            </form>
            {answer and <p>{answer}</p>}
        </section>
    </div>
}
