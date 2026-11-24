import from "@jac/runtime" { Link, useNavigate, useParams, jacIsLoggedIn }
import from store { PersonView, PersonSummary, get_person, connect, set_job, suggestions, remove_person, list_people }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        posts: list[PostView] = [],
        suggested: list[str] = [],
        connectName: str = "",
        company: str = "",
        title: str = "",
        postText: str = "",
        error: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry {
        if not jacIsLoggedIn() { nav("/login"); return; }
        load();
    }

    async def load {
        person = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        all_people = await list_people();
        target_lower = connectName.strip().lower();
        found: PersonSummary | None = None;
        for pp in all_people {
            if pp.name.lower() == target_lower { found = pp; }
        }
        if found is None {
            error = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(personId, found.id);
        if not ok {
            error = "No such person";
            return;
        }
        error = "";
        connectName = "";
        await load();
    }

    async def saveJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        company = "";
        title = "";
        await load();
    }

    async def addPost(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, postText);
        postText = "";
        await load();
    }

    async def doRemove {
        await remove_person(personId);
        nav("/people");
    }

    <div>
        <Link to="/people">All people</Link>
        {person and <div>
            <h1>{person.name}</h1>
            <p>{person.headline}</p>
            <p>Skills: {", ".join(person.skills) if len(person.skills) > 0 else "none"}</p>
            <p>Works at: {(person.title + " at " + person.company) if person.company != "" else "none"}</p>
            <h2>Connections</h2>
            <ul>
                {[
                    <li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li>
                    for c in person.connections
                ]}
            </ul>
            <p>Suggested: {", ".join(suggested) if len(suggested) > 0 else "none"}</p>
        </div>}
        <form onSubmit={doConnect}>
            <input placeholder="Connect with" value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {error and <p>{error}</p>}
        <form onSubmit={saveJob}>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={addPost}>
            <input placeholder="Write a post" value={postText}
                onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[<li key={i}>{posts[i].author}: {posts[i].text}</li> for i in range(len(posts))]}
        </ul>
        <button onClick={lambda { doRemove(); }}>Remove person</button>
    </div>
}
