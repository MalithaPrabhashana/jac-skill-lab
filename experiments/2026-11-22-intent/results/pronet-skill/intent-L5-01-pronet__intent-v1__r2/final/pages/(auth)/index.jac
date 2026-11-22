import from "@jac/runtime" { Link }
import from store { PersonSummary, add_person, list_people }

def:pub HomePage -> JsxPage {
    has people: list[PersonSummary] = [],
        name: str = "",
        headline: str = "",
        skillsText: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        people = await list_people();
    }

    async def addPerson(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skills);
        if made is None {
            error = "Name is required";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skillsText = "";
        await load();
    }

    <div>
        <h2>People in your network</h2>
        <form onSubmit={addPerson} style={{"display": "flex", "flexDirection": "column", "gap": "8px", "maxWidth": "420px", "marginBottom": "24px"}}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills (comma separated)" value={skillsText}
                onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
            <button type="submit">Add person</button>
            {error and <p style={{"color": "red"}}>{error}</p>}
        </form>

        {len(people) == 0 and <p>No people yet. Add one above.</p>}
        <ul style={{"listStyle": "none", "padding": 0}}>
            {[
                <li key={p.id} style={{"border": "1px solid #ddd", "borderRadius": "6px", "padding": "10px", "marginBottom": "8px"}}>
                    <Link to={"/people/" + p.id}><strong>{p.name}</strong></Link>
                    <div>{p.headline}</div>
                    {len(p.skills) > 0 and <div style={{"color": "#666", "fontSize": "0.9em"}}>{", ".join(p.skills)}</div>}
                </li>
                for p in people
            ]}
        </ul>
    </div>
}
