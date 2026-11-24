import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    PersonSummary, PersonView, Suggestion, get_person, list_people, connect, suggestions,
    intro_path, remove_person
}
import from ai { Brief, person_brief }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[Suggestion] = [],
        other: str = "",
        error: str = "",
        target: str = "",
        path: str = "",
        brief: Brief | None = None;

    params = useParams();
    nav = useNavigate();
    person_id: str = params["id"];

    # Re-runs when the id changes: going from one person's page to another reuses this component.
    can with [person_id] entry {
        brief = None;
        error = "";
        path = "";
        load();
    }

    async def load {
        person = await get_person(person_id);
        suggested = await suggestions(person_id);
    }

    async def lookup(text: str) -> PersonSummary | None {
        all: list[PersonSummary] = [];
        all = await list_people();
        hits = [p for p in all if p.name.lower() == text.strip().lower()];
        return hits[0] if hits else None;
    }

    async def add_connection(e: FormEvent) {
        e.preventDefault();
        found: PersonSummary | None = None;
        found = await lookup(other);
        if found is None {
            error = "No such person";
            return;
        }
        await connect(person_id, found.id);
        error = "";
        other = "";
        await load();
    }

    async def find_path(e: FormEvent) {
        e.preventDefault();
        found: PersonSummary | None = None;
        names: list[str] = [];
        found = await lookup(target);
        if found is not None {
            names = await intro_path(person_id, found.id);
        }
        path = ("Path: " + " > ".join(names)) if names else "No path";
    }

    async def get_brief {
        brief = await person_brief(person_id);
    }

    async def remove {
        await remove_person(person_id);
        nav("/people");
    }

    shown = ", ".join([f"{s.name} ({s.shared})" for s in suggested]);

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name if person else ""}</h1>
        <p>{person.about if person else ""}</p>
        <h2>Connections</h2>
        <ul>
            {[<li key={c.id}><Link to={f"/people/{c.id}"}>{c.name}</Link></li> for c in (person.connections if person else [])]}
        </ul>
        <form onSubmit={add_connection}>
            <input
                value={other}
                placeholder="Connect to"
                onChange={lambda (e: ChangeEvent) { other = e.target.value; }}
            />
            <button type="submit">Connect</button>
        </form>
        {<p>{error}</p> if error else None}
        <p>{"Suggestions: " + (shown if shown else "none")}</p>
        <form onSubmit={find_path}>
            <input
                value={target}
                placeholder="Path to"
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}
            />
            <button type="submit">Find path</button>
        </form>
        {<p>{path}</p> if path else None}
        <button onClick={lambda { get_brief(); }}>Get brief</button>
        {<div><p>{brief.headline}</p><p>{"Topics: " + ", ".join(brief.topics)}</p></div> if brief else None}
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
