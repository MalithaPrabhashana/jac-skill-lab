import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, list_people, remove_person, connect, set_job, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectTarget: str = "",
        connectError: str = "",
        company: str = "",
        title: str = "",
        postText: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry {
        view = None;
        suggested = [];
        posts = [];
        connectError = "";
        load();
    }

    async def load {
        view = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = [];
        people = await list_people();
        wanted = connectTarget.strip().lower();
        target: PersonSummary | None = None;
        for p in people {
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

    async def doSaveJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        await load();
        company = "";
        title = "";
    }

    async def doPost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, postText);
        postText = "";
    }

    async def doRemove {
        await remove_person(personId);
        nav("/people");
    }

    skillsText = ", ".join(view.skills) if (view and view.skills) else "none";
    jobText = (view.title + " at " + view.company) if (view and view.company) else "none";
    suggestedText = ", ".join(suggested) if suggested else "none";
    connections = view.connections if view else [];

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.headline if view else ""}</p>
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
            <input placeholder="Connect with" value={connectTarget}
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={doSaveJob}>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={doPost}>
            <input placeholder="Write a post" value={postText}
                onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[
                <li key={p.author + ":" + p.text}>{p.author + ": " + p.text}</li>
                for p in posts
            ]}
        </ul>
        <button onClick={lambda { doRemove(); }}>Remove person</button>
    </div>
}
