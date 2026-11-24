import from "@jac/runtime" { Link }
import from server.models { Person }
import from server.network { add_person, list_people }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        name: str = "",
        headline: str = "",
        skills: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        skill_list: list[str] = [s.strip() for s in skills.split(",") if s.strip()];
        made: Person | None = None;
        made = await add_person(name=name, headline=headline, skills=skill_list);
        if made is None {
            error = "Name is required";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skills = "";
        await load();
    }

    <div>
        <h1>People</h1>
        <form onSubmit={submit} className="card">
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills (comma separated)" value={skills}
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {error and <p className="error">{error}</p>}
        <ul className="person-list">
            {[
                <li key={jid(p)} className="card">
                    <Link to={"/people/" + jid(p)}>{p.name}</Link>
                    <span> — {p.headline}</span>
                </li>
                for p in people
            ]}
        </ul>
        {len(people) == 0 and <p>No people yet. Add your first person above.</p>}
    </div>
}
