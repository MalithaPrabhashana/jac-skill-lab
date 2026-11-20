import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    PersonView, PersonSummary,
    get_person, connect, set_job, list_people, suggestions, remove_person
}
import from feed { PostView, add_post, feed }

def:pub PersonDetailPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [],
        connectName: str = "",
        connectError: str = "",
        company: str = "",
        jobTitle: str = "",
        postText: str = "";

    params = useParams();
    personId = params["id"];
    nav = useNavigate();

    can with entry { loadPerson(); }

    async def loadPerson {
        person = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def handleConnect -> None {
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == connectName.lower() {
                target = p;
            }
        }
        if target is None {
            connectError = "No such person";
            return;
        }
        connectError = "";
        await connect(personId, target.id);
        connectName = "";
        await loadPerson();
    }

    async def handleSaveJob {
        await set_job(personId, company, jobTitle);
        await loadPerson();
    }

    async def handlePost {
        await add_post(personId, postText);
        postText = "";
        await loadPerson();
    }

    async def handleRemove {
        await remove_person(personId);
        nav("/people");
    }

    if person is None {
        return <p>Loading...</p>;
    }

    skillsText = ", ".join(person.skills) if len(person.skills) > 0 else "none";
    workText = f"{person.title} at {person.company}" if person.title != "" else "none";
    suggestedText = ", ".join(suggested) if len(suggested) > 0 else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name}</h1>
        <p>{person.headline}</p>
        <p>{f"Skills: {skillsText}"}</p>
        <p>{f"Works at: {workText}"}</p>
        <h2>Connections</h2>
        <ul>
            {for c in person.connections {
                <li key={c.id}><Link to={f"/people/{c.id}"}>{c.name}</Link></li>
            }}
        </ul>
        <p>{f"Suggested: {suggestedText}"}</p>

        <form>
            <input
                placeholder="Connect with"
                value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}
            />
            <button type="button" onClick={handleConnect}>Connect</button>
        </form>
        {if connectError { <p>{connectError}</p> }}

        <form>
            <input
                placeholder="Company"
                value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}
            />
            <input
                placeholder="Job title"
                value={jobTitle}
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}
            />
            <button type="button" onClick={handleSaveJob}>Save job</button>
        </form>

        <form>
            <input
                placeholder="Write a post"
                value={postText}
                onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}
            />
            <button type="button" onClick={handlePost}>Post</button>
        </form>

        <h2>Feed</h2>
        <ul>
            {for post in posts {
                <li key={f"{post.author}:{post.text}"}>{f"{post.author}: {post.text}"}</li>
            }}
        </ul>

        <button type="button" onClick={handleRemove}>Remove person</button>
    </div>
}
