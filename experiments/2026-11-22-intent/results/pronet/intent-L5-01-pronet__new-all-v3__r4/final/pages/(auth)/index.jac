import from "@jac/runtime" { Link }
import from models { Person, add_person, list_people }

def:pub Dashboard -> JsxPage {
    has people: list[Person] = [],
        name: str = "",
        headline: str = "",
        company: str = "",
        skillsText: str = "",
        error: str = "",
        showForm: bool = False;

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: Person | None = None;
        made = await add_person(name, headline, company, skills);
        if made is None {
            error = "Name is required.";
            return;
        }
        error = "";
        name = "";
        headline = "";
        company = "";
        skillsText = "";
        showForm = False;
        await load();
    }

    <div>
        <div className="card">
            <div className="row-flex row-between">
                <h2>Your network</h2>
                <button className="btn" onClick={lambda { showForm = not showForm; }}>
                    {"Cancel" if showForm else "+ Add person"}
                </button>
            </div>
            {showForm and <form onSubmit={submit}>
                <label>Name</label>
                <input placeholder="Jane Doe" value={name}
                    onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                <label>Headline</label>
                <input placeholder="Senior Backend Engineer" value={headline}
                    onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                <label>Company</label>
                <input placeholder="Acme Corp" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <label>Skills (comma separated)</label>
                <input placeholder="Python, SQL, Leadership" value={skillsText}
                    onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                {error and <p className="error">{error}</p>}
                <button type="submit" className="btn">Save person</button>
            </form>}
        </div>
        <div className="card">
            {len(people) == 0 and <p className="muted">No one in your network yet. Add your first person above.</p>}
            {[
                <Link to={"/people/" + jid(p)} className="plain" key={jid(p)}>
                    <div className="person-row">
                        <div className="row-flex">
                            <div className="avatar">{p.name[0].upper() if p.name else "?"}</div>
                            <div>
                                <div className="person-name">{p.name}</div>
                                <div className="muted">{p.headline}{" · " + p.company if p.company else ""}</div>
                            </div>
                        </div>
                    </div>
                </Link>
                for p in people
            ]}
        </div>
    </div>
}
