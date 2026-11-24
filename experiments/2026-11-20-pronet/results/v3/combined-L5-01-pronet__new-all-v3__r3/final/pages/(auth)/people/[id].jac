import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, PersonSummary, get_person, connect, set_job, remove_person, list_people, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectName: str = "",
        connectError: str = "",
        company: str = "",
        title: str = "",
        postText: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        people: list[PersonSummary] = [];
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == connectName.strip().lower() {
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

    async def removePerson {
        await remove_person(personId);
        nav("/people");
    }

    <div>
        <Link to="/people">All people</Link>
        {person and <div>
            <h2>{person.name}</h2>
            <p>{person.headline}</p>
            <p>Skills: {", ".join(person.skills) if len(person.skills) > 0 else "none"}</p>
            <p>Works at: {(person.title + " at " + person.company) if person.company else "none"}</p>
            <h3>Connections</h3>
            <ul>
                {[<li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li> for c in person.connections]}
            </ul>
            <p>Suggested: {", ".join(suggested) if len(suggested) > 0 else "none"}</p>
        </div>}
        <form onSubmit={doConnect}>
            <input placeholder="Connect with" value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {connectError and <p>{connectError}</p>}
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
        <h3>Feed</h3>
        <ul>
            {[<li key={str(i)}>{posts[i].author + ": " + posts[i].text}</li> for i in range(len(posts))]}
        </ul>
        <button onClick={lambda { removePerson(); }}>Remove person</button>
    </div>
}
