import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, PersonSummary, get_person, list_people, connect, set_job, suggestions,
                    remove_person }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectTarget: str = "",
        connectError: str = "",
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

    async def submitConnect(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = [];
        people = await list_people();
        wanted = connectTarget.strip().lower();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                target = p;
            }
        }
        if target is None {
            connectError = "No such person";
            return;
        }
        await connect(personId, target.id);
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

    async def removePerson {
        await remove_person(personId);
        nav("/people");
    }

    skillsText = ", ".join(view.skills) if (view is not None and len(view.skills) > 0) else "none";
    jobText = (view.title + " at " + view.company) if (view is not None and view.company) else "none";
    suggestedText = ", ".join(suggested) if len(suggested) > 0 else "none";
    connections: list[PersonSummary] = view.connections if view is not None else [];

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view is not None else ""}</h1>
        <p>{view.headline if view is not None else ""}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <ul>
            {[<li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li> for p in connections]}
        </ul>
        <p>{"Suggested: " + suggestedText}</p>
        <form onSubmit={submitConnect}>
            <input value={connectTarget} placeholder="Connect with"
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={submitJob}>
            <input value={company} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input value={title} placeholder="Job title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={submitPost}>
            <input value={draft} placeholder="Write a post"
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[<li key={idx}>{posts[idx].author + ": " + posts[idx].text}</li> for idx in range(len(posts))]}
        </ul>
        <button onClick={lambda { removePerson(); }}>Remove person</button>
    </div>
}
