import from "@jac/runtime" { Link, useParams }
import from store.people { Person, get_person, update_person, connect_people, connections_of, suggestions_for, Suggestion, list_people }
import from store.posts { Post, FeedItem, add_post, feed_for }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        connections: list[Person] = [],
        suggestions: list[Suggestion] = [],
        feed: list[FeedItem] = [],
        allPeople: list[Person] = [],
        headline: str = "",
        skills: str = "",
        company: str = "",
        editError: str = "",
        connectTarget: str = "",
        connectError: str = "",
        postText: str = "",
        postError: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is not None {
            headline = person.headline;
            skills = ", ".join(person.skills);
            company = person.company;
        }
        connections = await connections_of(personId);
        suggestions = await suggestions_for(personId);
        feed = await feed_for(personId);
        allPeople = await list_people();
    }

    async def saveEdit(e: FormEvent) {
        e.preventDefault();
        skillList: list[str] = [s.strip() for s in skills.split(",") if s.strip()];
        ok: bool = False;
        ok = await update_person(personId, headline, skillList, company);
        if not ok {
            editError = "Could not save";
            return;
        }
        editError = "";
        await load();
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        if not connectTarget {
            return;
        }
        ok: bool = False;
        ok = await connect_people(personId, connectTarget);
        if not ok {
            connectError = "Already connected or invalid";
            return;
        }
        connectError = "";
        connectTarget = "";
        await load();
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        made: Post | None = None;
        made = await add_post(personId, postText);
        if made is None {
            postError = "Post cannot be empty";
            return;
        }
        postError = "";
        postText = "";
        await load();
    }

    <div>
        <Link to="/">Back to network</Link>
        {person is None and <p>Person not found.</p>}
        {person is not None and <div>
            <h1>{person.name}</h1>

            <section>
                <h2>Profile</h2>
                <form onSubmit={saveEdit}>
                    <input placeholder="Headline" value={headline}
                        onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                    <input placeholder="Skills (comma separated)" value={skills}
                        onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
                    <input placeholder="Company" value={company}
                        onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                    <button type="submit">Save</button>
                </form>
                {editError and <p>{editError}</p>}
            </section>

            <section>
                <h2>Write a post</h2>
                <form onSubmit={submitPost}>
                    <input placeholder="What's on your mind?" value={postText}
                        onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                    <button type="submit">Post</button>
                </form>
                {postError and <p>{postError}</p>}
            </section>

            <section>
                <h2>Connect to someone</h2>
                <form onSubmit={doConnect}>
                    <select value={connectTarget}
                        onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                        <option value="">Choose a person</option>
                        {[
                            <option key={jid(o)} value={jid(o)}>{o.name}</option>
                            for o in allPeople if jid(o) != personId
                        ]}
                    </select>
                    <button type="submit">Connect</button>
                </form>
                {connectError and <p>{connectError}</p>}
            </section>

            <section>
                <h2>Connections ({len(connections)})</h2>
                <ul>
                    {[<li key={jid(c)}><Link to={"/people/" + jid(c)}>{c.name}</Link></li> for c in connections]}
                </ul>
            </section>

            <section>
                <h2>People you may know</h2>
                <ul>
                    {[
                        <li key={jid(s.person)}>
                            <Link to={"/people/" + jid(s.person)}>{s.person.name}</Link> - {s.mutual} mutual connections
                        </li>
                        for s in suggestions
                    ]}
                </ul>
            </section>

            <section>
                <h2>Feed</h2>
                <ul>
                    {[
                        <li key={jid(f.post)}><strong>{f.author.name}</strong>: {f.post.content}</li>
                        for f in feed
                    ]}
                </ul>
            </section>
        </div>}
    </div>
}
