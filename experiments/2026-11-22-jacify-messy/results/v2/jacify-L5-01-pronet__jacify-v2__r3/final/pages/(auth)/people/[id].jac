import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, list_people, connect, set_job, suggestions,
                    remove_person }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectTarget: str = "",
        connectError: str = "",
        jobCompany: str = "",
        jobTitle: str = "",
        postDraft: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry { load(); }

    async def load {
        view = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def findByName(name: str) -> PersonSummary | None {
        wanted = name.strip().lower();
        all: list[PersonSummary] = [];
        all = await list_people();
        for p in all {
            if p.name.lower() == wanted {
                return p;
            }
        }
        return None;
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        target: PersonSummary | None = None;
        target = await findByName(connectTarget);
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
        await set_job(personId, jobCompany, jobTitle);
        jobCompany = "";
        jobTitle = "";
        await load();
    }

    async def doPost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, postDraft);
        postDraft = "";
        await load();
    }

    async def doRemove {
        await remove_person(personId);
        nav("/people");
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.headline if view else ""}</p>
        <p>{"Skills: " + (", ".join(view.skills) if view and view.skills else "none")}</p>
        <p>{"Works at: " + (view.title + " at " + view.company if view and view.company else "none")}</p>
        <h2>Connections</h2>
        <ul>
            {[
                <li key={c.id}>
                    <Link to={"/people/" + c.id}>{c.name}</Link>
                </li>
                for c in (view.connections if view else [])
            ]}
        </ul>
        <p>{"Suggested: " + (", ".join(suggested) if suggested else "none")}</p>
        <form onSubmit={doConnect}>
            <input value={connectTarget} placeholder="Connect with"
                onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={doSaveJob}>
            <input value={jobCompany} placeholder="Company"
                onChange={lambda (e: ChangeEvent) { jobCompany = e.target.value; }}/>
            <input value={jobTitle} placeholder="Job title"
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={doPost}>
            <input value={postDraft} placeholder="Write a post"
                onChange={lambda (e: ChangeEvent) { postDraft = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[<li key={p.author + p.text}>{p.author + ": " + p.text}</li> for p in posts]}
        </ul>
        <button onClick={lambda { doRemove(); }}>Remove person</button>
    </div>
}
