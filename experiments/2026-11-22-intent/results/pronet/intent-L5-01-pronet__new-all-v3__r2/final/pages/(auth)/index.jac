import from "@jac/runtime" { Link }
import from network { Person, add_person, list_people }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        name: str = "",
        headline: str = "",
        skillsText: str = "",
        company: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def create(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: Person | None = None;
        made = await add_person(name, headline, skills, company);
        if made is None {
            error = "Name is required";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skillsText = "";
        company = "";
        await load();
    }

    <div>
        <h1>People</h1>
        <form onSubmit={create}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills (comma separated)" value={skillsText}
                onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(p)}>
                    <Link to={"/people/" + jid(p)}>{p.name}</Link> — {p.headline}
                </li>
                for p in people
            ]}
        </ul>
    </div>
}
