import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, PersonSummary, get_person, connect, set_job, remove_person, list_people, suggestions }
import from feed { PostView, add_post, feed }

def:pub PersonDetailPage -> JsxPage {
    params = useParams();
    personId = params["id"];
    nav = useNavigate();

    has view: PersonView | None = None,
        posts: list[PostView] = [],
        suggested: list[str] = [],
        connectName: str = "",
        connectError: str = "",
        company: str = "",
        jobTitle: str = "",
        postText: str = "";

    can with [personId] entry {
        loadAll();
    }

    async def loadAll -> None {
        if not personId {
            return;
        }
        view = await get_person(personId);
        posts = await feed(personId);
        suggested = await suggestions(personId);
    }

    async def handleConnect(e: FormEvent) -> None {
        e.preventDefault();
        if not personId {
            return;
        }
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == connectName.strip().lower() {
                target = p;
            }
        }
        if target is None {
            connectError = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(personId, target.id);
        if not ok {
            connectError = "No such person";
            return;
        }
        connectError = "";
        connectName = "";
        await loadAll();
    }

    async def handleSaveJob(e: FormEvent) -> None {
        e.preventDefault();
        if not personId {
            return;
        }
        await set_job(personId, company, jobTitle);
        view = await get_person(personId);
    }

    async def handlePost(e: FormEvent) -> None {
        e.preventDefault();
        if not personId {
            return;
        }
        if not postText.strip() {
            return;
        }
        await add_post(personId, postText);
        postText = "";
    }

    async def handleRemove -> None {
        if not personId {
            return;
        }
        await remove_person(personId);
        nav("/people");
    }

    if view is None {
        return <p>Loading...</p>;
    }

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name}</h1>
        <p>{view.headline}</p>
        <p>Skills: {", ".join(view.skills) if len(view.skills) > 0 else "none"}</p>
        <p>Works at: {f"{view.title} at {view.company}" if view.company != "" else "none"}</p>

        <h2>Connections</h2>
        <ul>
            {for c in view.connections {
                <li key={c.id}>
                    <Link to={f"/people/{c.id}"}>{c.name}</Link>
                </li>
            }}
        </ul>

        <p>Suggested: {", ".join(suggested) if len(suggested) > 0 else "none"}</p>

        <form onSubmit={handleConnect}>
            <input
                type="text"
                placeholder="Connect with"
                value={connectName}
                onChange={lambda (e: ChangeEvent) { connectName = e.target.value; }}
            />
            <button type="submit">Connect</button>
        </form>
        {if connectError {
            <p>{connectError}</p>
        }}

        <form onSubmit={handleSaveJob}>
            <input
                type="text"
                placeholder="Company"
                value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}
            />
            <input
                type="text"
                placeholder="Job title"
                value={jobTitle}
                onChange={lambda (e: ChangeEvent) { jobTitle = e.target.value; }}
            />
            <button type="submit">Save job</button>
        </form>

        <form onSubmit={handlePost}>
            <input
                type="text"
                placeholder="Write a post"
                value={postText}
                onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}
            />
            <button type="submit">Post</button>
        </form>

        <h2>Feed</h2>
        <ul>
            {for (idx, post) in enumerate(posts) {
                <li key={idx}>{post.author}: {post.text}</li>
            }}
        </ul>

        <button onClick={handleRemove}>Remove person</button>
    </div>
}
