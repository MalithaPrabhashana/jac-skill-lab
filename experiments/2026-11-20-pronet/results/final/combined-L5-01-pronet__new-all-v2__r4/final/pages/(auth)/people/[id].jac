import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, connect, set_job, remove_person,
                    list_people, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonDetailPage -> JsxPage {
    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectName: str = "",
        connectError: str = "",
        company: str = "",
        jobTitle: str = "",
        postText: str = "";

    can with [personId] entry { load(); }

    async def load {
        view = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        all = await list_people();
        nm = connectName.strip().lower();
        target: PersonSummary | None = None;
        for p in all {
            if p.name.lower() == nm {
                target = p;
                break;
            }
        }
        if target is None {
            connectError = "No such person";
            return;
        }
        connectError = "";
        await connect(personId, target.id);
        connectName = "";
        await load();
    }

    async def doSaveJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, jobTitle);
        company = "";
        jobTitle = "";
        await load();
    }

    async def doPost(e: FormEvent) {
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
        {view and
            <div>
                <h1>{view.name}</h1>
                <p>{view.headline}</p>
                <p>Skills: {", ".join(view.skills) if view.skills else "none"}</p>
                <p>Works at: {(view.title + " at " + view.company) if view.company else "none"}</p>
                <h2>Connections</h2>
                <ul>
                    {[
                        <li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li>
                        for c in view.connections
                    ]}
                </ul>
                <p>Suggested: {", ".join(suggested) if suggested else "none"}</p>
            </div>
        }
        <form onSubmit={doConnect}>
            <input placeholder="Connect with" value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
        <form onSubmit={doSaveJob}>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Job title" value={jobTitle}
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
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
                <li key={str(i)}>{posts[i].author}: {posts[i].text}</li>
                for i in range(len(posts))
            ]}
        </ul>
        <button onClick={lambda { doRemove(); }}>Remove person</button>
    </div>
}
