import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, list_people, connect, set_job, suggestions, remove_person }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectName: str = "",
        connectError: str = "",
        company: str = "",
        jobTitle: str = "",
        postText: str = "";

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is not None {
            suggested = await suggestions(personId);
            posts = await feed(personId);
        }
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        target_id = "";
        people: list[PersonSummary] = [];
        people = await list_people();
        for p in people {
            if p.name.lower() == connectName.strip().lower() {
                target_id = p.id;
            }
        }
        if not target_id {
            connectError = "No such person";
            return;
        }
        ok = await connect(personId, target_id);
        if not ok {
            connectError = "No such person";
            return;
        }
        connectError = "";
        connectName = "";
        await load();
    }

    async def saveJob(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, jobTitle);
        company = "";
        jobTitle = "";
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
            <p>Skills: {", ".join(person.skills) if person.skills else "none"}</p>
            <p>Works at: {(person.title + " at " + person.company) if person.company else "none"}</p>
            <h3>Connections</h3>
            <ul>
                {[
                    <li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li>
                    for c in person.connections
                ]}
            </ul>
            <p>Suggested: {", ".join(suggested) if suggested else "none"}</p>
            <form onSubmit={doConnect}>
                <input placeholder="Connect with" value={connectName}
                    onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}/>
                <button type="submit">Connect</button>
            </form>
            {connectError and <p>{connectError}</p>}
            <form onSubmit={saveJob}>
                <input placeholder="Company" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <input placeholder="Job title" value={jobTitle}
                    onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}/>
                <button type="submit">Save job</button>
            </form>
            <form onSubmit={addPost}>
                <input placeholder="Write a post" value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
            </form>
            <h3>Feed</h3>
            <ul>
                {[<li key={i}>{posts[i].author}: {posts[i].text}</li> for i in range(len(posts))]}
            </ul>
            <button onClick={lambda { removePerson(); }}>Remove person</button>
        </div>}
    </div>
}
