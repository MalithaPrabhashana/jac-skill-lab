import from "@jac/runtime" { Link }
import from network { Person, add_person, list_people }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        name: str = "",
        headline: str = "",
        skillsCsv: str = "",
        company: str = "",
        title: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: Person | None = None;
        made = await add_person(name, headline, skillsCsv, company, title);
        if made is None {
            error = "Name is required";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skillsCsv = "";
        company = "";
        title = "";
        await load();
    }

    <div>
        <h1>My network</h1>
        <p>Keep track of the people you know, how they're connected, and what they post.</p>

        <h2>Add a person</h2>
        <form onSubmit={submit}>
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
        {error and <p className="error">{error}</p>}

        <h2>People ({len(people)})</h2>
        {len(people) == 0 and <p>Nobody added yet.</p>}
        <ul>
            {[
                <li key={jid(p)}>
                    <Link to={"/people/" + jid(p)}>{p.name}</Link>
                    <span>{p.headline}</span>
                    {p.company and <span>· {p.title} at {p.company}</span>}
                </li>
                for p in people
            ]}
        </ul>
    </div>
}
