import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    PersonSummary, PersonView, get_person, list_people, connect, suggestions, set_job, remove_person
}
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        target: str = "",
        company: str = "",
        title: str = "",
        draft: str = "",
        error: str = "";

    params = useParams();
    nav = useNavigate();
    person_id: str = params["id"];

    # Re-runs when the id changes: going from one person's page to another reuses this component.
    can with [person_id] entry {
        error = "";
        load();
    }

    async def load {
        person = await get_person(person_id);
        suggested = await suggestions(person_id);
        posts = await feed(person_id);
    }

    async def add_connection(e: FormEvent) {
        e.preventDefault();
        all: list[PersonSummary] = [];
        all = await list_people();
        hits = [p for p in all if p.name.lower() == target.strip().lower()];
        if not hits {
            error = "No such person";
            return;
        }
        await connect(person_id, hits[0].id);
        error = "";
        target = "";
        await load();
    }

    async def save_job(e: FormEvent) {
        e.preventDefault();
        await set_job(person_id, company, title);
        company = "";
        title = "";
        await load();
    }

    async def write(e: FormEvent) {
        e.preventDefault();
        await add_post(person_id, draft);
        draft = "";
    }

    async def remove {
        await remove_person(person_id);
        nav("/people");
    }

    skills_text = ", ".join(person.skills) if person and person.skills else "none";
    job_text = f"{person.title} at {person.company}" if person and person.company else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name if person else ""}</h1>
        <p>{person.headline if person else ""}</p>
        <p>{"Skills: " + skills_text}</p>
        <p>{"Works at: " + job_text}</p>
        <h2>Connections</h2>
        <ul>
            {[<li key={c.id}><Link to={f"/people/{c.id}"}>{c.name}</Link></li> for c in (person.connections if person else [])]}
        </ul>
        <p>{"Suggested: " + (", ".join(suggested) if suggested else "none")}</p>
        <form onSubmit={add_connection}>
            <input value={target} placeholder="Connect with"
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }} />
            <button type="submit">Connect</button>
        </form>
        {<p>{error}</p> if error else None}
        <form onSubmit={save_job}>
            <input value={company} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }} />
            <input value={title} placeholder="Job title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }} />
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={write}>
            <input value={draft} placeholder="Write a post"
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }} />
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[<li key={i}>{f"{p.author}: {p.text}"}</li> for (i, p) in enumerate(posts)]}
        </ul>
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
