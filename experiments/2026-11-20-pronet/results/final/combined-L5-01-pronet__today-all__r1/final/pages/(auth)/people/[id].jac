import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, PersonSummary, get_person, list_people, connect, set_job, remove_person, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonPage -> JsxPage {
    has person: PersonView | None = None,
        connectName: str = "",
        connectError: str = "",
        jobCompany: str = "",
        jobTitle: str = "",
        postText: str = "",
        feedPosts: list[PostView] = [],
        suggested: list[str] = [];

    params = useParams();
    personId = params["id"];
    nav = useNavigate();

    can with entry { loadAll(); }

    async def loadPerson {
        person = await get_person(personId);
        suggested = await suggestions(personId);
    }

    async def loadFeed {
        feedPosts = await feed(personId);
    }

    async def loadAll {
        await loadPerson();
        await loadFeed();
    }

    async def handle_connect -> None {
        people: list[PersonSummary] = [];
        people = await list_people();
        target = connectName.strip().lower();
        matchId: str | None = None;
        for p in people {
            if p.name.lower() == target {
                matchId = p.id;
            }
        }
        if matchId is None {
            connectError = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(personId, matchId);
        if ok {
            connectError = "";
            connectName = "";
            await loadPerson();
            await loadFeed();
        } else {
            connectError = "No such person";
        }
    }

    async def handle_set_job {
        await set_job(personId, jobCompany, jobTitle);
        jobCompany = "";
        jobTitle = "";
        await loadPerson();
    }

    async def handle_post {
        await add_post(personId, postText);
        postText = "";
        await loadFeed();
    }

    async def handle_remove {
        await remove_person(personId);
        nav("/people");
    }

    if person is None {
        return <div><Link to="/people">All people</Link><p>Not found</p></div>;
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name}</h1>
        <p>{person.headline}</p>
        <p>Skills: {", ".join(person.skills) if len(person.skills) > 0 else "none"}</p>
        <p>Works at: {f"{person.title} at {person.company}" if person.company != "" else "none"}</p>

        <h2>Connections</h2>
        <ul>
            {for c in person.connections {
                <li key={c.id}><Link to={f"/people/{c.id}"}>{c.name}</Link></li>
            }}
        </ul>
        <p>Suggested: {", ".join(suggested) if len(suggested) > 0 else "none"}</p>

        <form>
            <input placeholder="Connect with" value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }} />
            <button type="button" onClick={handle_connect}>Connect</button>
        </form>
        {if connectError != "" { <p>{connectError}</p> }}

        <form>
            <input placeholder="Company" value={jobCompany}
                onChange={lambda (e: ChangeEvent) { jobCompany = e.target.value; }} />
            <input placeholder="Job title" value={jobTitle}
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }} />
            <button type="button" onClick={handle_set_job}>Save job</button>
        </form>

        <form>
            <input placeholder="Write a post" value={postText}
                onChange={lambda (e: ChangeEvent) { postText = e.target.value; }} />
            <button type="button" onClick={handle_post}>Post</button>
        </form>

        <h2>Feed</h2>
        <ul>
            {for (i, post) in enumerate(feedPosts) {
                <li key={i}>{f"{post.author}: {post.text}"}</li>
            }}
        </ul>

        <button type="button" onClick={handle_remove}>Remove person</button>
    </div>
}
