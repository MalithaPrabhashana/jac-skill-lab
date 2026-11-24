import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, PersonSummary, get_person, connect, set_job, remove_person,
                    list_people, suggestions }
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

    async def doConnect(e: FormEvent) {
        e.preventDefault();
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

    async def doSetJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        company = "";
        title = "";
        await load();
    }

    async def doPost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
        await load();
    }

    async def removePerson {
        await remove_person(personId);
        nav("/people");
    }

    skillsText: str = ", ".join(view.skills) if (view is not None and view.skills) else "none";
    jobText: str = (view.title + " at " + view.company) if (view is not None and view.company) else "none";
    suggestedText: str = ", ".join(suggested) if suggested else "none";
    connections: list[PersonSummary] = view.connections if view is not None else [];

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view is not None else ""}</h1>
        <p>{view.headline if view is not None else ""}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <ul>
            {[
                <li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li>
                for c in connections
            ]}
        </ul>
        <p>{"Suggested: " + suggestedText}</p>
        <form onSubmit={doConnect}>
            <input value={connectTarget} placeholder="Connect with"
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={doSetJob}>
            <input value={company} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input value={title} placeholder="Job title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={doPost}>
            <input value={draft} placeholder="Write a post"
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[
                <li key={i}>{posts[i].author + ": " + posts[i].text}</li>
                for i in range(len(posts))
            ]}
        </ul>
        <button onClick={lambda { removePerson(); }}>Remove person</button>
    </div>
}
