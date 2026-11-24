import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, remove_person, connect, set_job,
                     suggestions, list_people }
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

    async def connectSubmit(e: FormEvent) {
        e.preventDefault();
        all: list[PersonSummary] = await list_people();
        wanted = connectTarget.strip().lower();
        target: PersonSummary | None = None;
        for p in all {
            if p.name.lower() == wanted {
                target = p;
                break;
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

    async def saveJobSubmit(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        company = "";
        title = "";
        await load();
    }

    async def postSubmit(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
        posts = await feed(personId);
    }

    async def remove {
        await remove_person(personId);
        nav("/people");
    }

    personName: str = "";
    personHeadline: str = "";
    connections: list[PersonSummary] = [];
    skillsText: str = "none";
    jobText: str = "none";
    if view is not None {
        personName = view.name;
        personHeadline = view.headline;
        connections = view.connections;
        if len(view.skills) > 0 {
            skillsText = ", ".join(view.skills);
        }
        if view.company {
            jobText = view.title + " at " + view.company;
        }
    }
    suggestedText = "none";
    if len(suggested) > 0 {
        suggestedText = ", ".join(suggested);
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{personName}</h1>
        <p>{personHeadline}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <ul>
            {[<li key={p.id}><Link to={"/people/" + p.id}>{p.name}</Link></li> for p in connections]}
        </ul>
        <p>{"Suggested: " + suggestedText}</p>
        <form onSubmit={connectSubmit}>
            <input placeholder="Connect with" value={connectTarget}
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={saveJobSubmit}>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={postSubmit}>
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
