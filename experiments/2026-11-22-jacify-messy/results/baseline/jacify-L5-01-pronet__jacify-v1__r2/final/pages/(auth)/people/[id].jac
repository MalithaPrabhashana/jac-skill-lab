import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, remove_person, connect, set_job, suggestions, list_people }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectTarget: str = "",
        connectError: str = "",
        company: str = "",
        jobTitle: str = "",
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

    async def findPersonByName(name: str) -> PersonSummary | None {
        wanted = name.strip().lower();
        people = await list_people();
        for p in people {
            if p.name.lower() == wanted {
                return p;
            }
        }
        return None;
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        target: PersonSummary | None = None;
        target = await findPersonByName(connectTarget);
        if target is None {
            connectError = "No such person";
            return;
        }
        connectError = "";
        connectTarget = "";
        await connect(personId, target.id);
        await load();
    }

    async def saveJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, jobTitle);
        company = "";
        jobTitle = "";
        await load();
    }

    async def writePost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
        await load();
    }

    async def remove {
        await remove_person(personId);
        nav("/people");
    }

    skillsText: str = "none";
    jobText: str = "none";
    suggestedText: str = "none";
    if view is not None {
        if view.skills {
            skillsText = ", ".join(view.skills);
        }
        if view.company {
            jobText = view.title + " at " + view.company;
        }
    }
    if suggested {
        suggestedText = ", ".join(suggested);
    }

    feedItems: list[JsxElement] = [];
    i = 0;
    for p in posts {
        feedItems.append(<li key={i}>{p.author + ": " + p.text}</li>);
        i += 1;
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.headline if view else ""}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <ul>
            {[
                <li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li>
                for p in (view.connections if view else [])
            ]}
        </ul>
        <p>{"Suggested: " + suggestedText}</p>
        <form onSubmit={doConnect}>
            <input type="text" value={connectTarget} placeholder="Connect with"
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={saveJob}>
            <input type="text" value={company} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input type="text" value={jobTitle} placeholder="Job title"
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={writePost}>
            <input type="text" value={draft} placeholder="Write a post"
                onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {feedItems}
        </ul>
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
