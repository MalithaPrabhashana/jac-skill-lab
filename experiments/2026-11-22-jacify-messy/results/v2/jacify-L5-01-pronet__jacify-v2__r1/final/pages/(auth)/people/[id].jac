import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, list_people, get_person, remove_person, connect, set_job, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectError: str = "",
        connectTarget: str = "",
        company: str = "",
        title: str = "",
        draft: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry { load(); }

    async def load {
        view = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def findByName(wanted: str) -> PersonSummary | None {
        all: list[PersonSummary] = [];
        all = await list_people();
        key = wanted.strip().lower();
        for p in all {
            if p.name.lower() == key {
                return p;
            }
        }
        return None;
    }

    async def submitConnect(e: FormEvent) {
        e.preventDefault();
        target: PersonSummary | None = None;
        target = await findByName(connectTarget);
        if target is None {
            connectError = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(personId, target.id);
        if not ok {
            connectError = "No such person";
            return;
        }
        connectError = "";
        connectTarget = "";
        await load();
    }

    async def submitJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        company = "";
        title = "";
        await load();
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
        await load();
    }

    async def remove {
        await remove_person(personId);
        nav("/people");
    }

    skillsText = ", ".join(view.skills) if view and view.skills else "none";
    jobText = (view.title + " at " + view.company) if view and view.company else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.headline if view else ""}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <ul>
            {[<li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li> for p in (view.connections if view else [])]}
        </ul>
        <p>{"Suggested: " + (", ".join(suggested) if suggested else "none")}</p>
        <form onSubmit={submitConnect}>
            <input placeholder="Connect with" value={connectTarget}
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={submitJob}>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={submitPost}>
            <input placeholder="Write a post" value={draft}
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[<li key={i}>{posts[i].author + ": " + posts[i].text}</li> for i in range(len(posts))]}
        </ul>
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
