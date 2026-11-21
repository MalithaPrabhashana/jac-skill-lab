import from "@jac/runtime" { Link, useNavigate, useParams }
import from store {
    PersonSummary, PersonView, Suggestion,
    connect, get_person, intro_path, list_people, remove_person, suggestions
}
import from ai { Brief, person_brief }

def:pub PersonPage -> JsxPage {
    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    has person: PersonView | None = None,
        shown: str = "none",
        other: str = "",
        error: str = "",
        target: str = "",
        path: str = "",
        brief: Brief | None = None;

    can with [personId] entry {
        brief = None;
        error = "";
        path = "";
        load();
    }

    async def load {
        person = await get_person(personId);
        suggested: list[Suggestion] = await suggestions(personId);
        parts: list[str] = [f"{s.name} ({s.shared})" for s in suggested];
        shown = ", ".join(parts) if len(parts) > 0 else "none";
    }

    async def findByName(text: str) -> PersonSummary | None {
        want = text.strip().lower();
        people: list[PersonSummary] = await list_people();
        for p in people {
            if p.name.lower() == want {
                return p;
            }
        }
        return None;
    }

    async def addConnection(e: FormEvent) {
        e.preventDefault();
        found: PersonSummary | None = None;
        found = await findByName(other);
        if found is None {
            error = "No such person";
            return;
        }
        await connect(personId, found.id);
        error = "";
        other = "";
        await load();
    }

    async def findPath(e: FormEvent) {
        e.preventDefault();
        found: PersonSummary | None = None;
        found = await findByName(target);
        names: list[str] = [];
        if found is not None {
            names = await intro_path(personId, found.id);
        }
        path = "Path: " + " > ".join(names) if len(names) > 0 else "No path";
    }

    async def getBrief {
        brief = await person_brief(personId);
    }

    async def remove {
        await remove_person(personId);
        nav("/people");
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name if person else ""}</h1>
        <p>{person.about if person else ""}</p>
        <h2>Connections</h2>
        <ul>
            {[
                <li key={c.id}>
                    <Link to={"/people/" + c.id}>{c.name}</Link>
                </li>
                for c in (person.connections if person else [])
            ]}
        </ul>
        <form onSubmit={addConnection}>
            <input placeholder="Connect to" value={other}
                onChange={lambda (e: ChangeEvent) { other = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {error and <p>{error}</p>}
        <p>{"Suggestions: " + shown}</p>
        <form onSubmit={findPath}>
            <input placeholder="Path to" value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}/>
            <button type="submit">Find path</button>
        </form>
        {path and <p>{path}</p>}
        <button onClick={lambda { getBrief(); }}>Get brief</button>
        {brief and <div>
            <p>{brief.headline}</p>
            <p>{"Topics: " + ", ".join(brief.topics)}</p>
        </div>}
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
