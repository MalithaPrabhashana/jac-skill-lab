import from "@jac/runtime" { Link, useParams }
import from network { Person, Suggestion, FeedItem, get_person, update_person, connect_people, list_connections, suggest_people, add_post, list_feed, list_people }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        connections: list[Person] = [],
        suggestions: list[Suggestion] = [],
        feed: list[FeedItem] = [],
        allPeople: list[Person] = [],
        headline: str = "",
        skillsText: str = "",
        company: str = "",
        postText: str = "",
        connectTarget: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is not None {
            headline = person.headline;
            skillsText = ", ".join(person.skills);
            company = person.company;
        }
        connections = await list_connections(personId);
        suggestions = await suggest_people(personId);
        feed = await list_feed(personId);
        allPeople = await list_people();
    }

    async def saveProfile(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        await update_person(personId, headline, skills, company);
        await load();
    }

    async def writePost(e: FormEvent) {
        e.preventDefault();
        made = await add_post(personId, postText);
        if made is None { return; }
        postText = "";
        await load();
    }

    async def connectTo(otherId: str) {
        connectTarget = "";
        await connect_people(personId, otherId);
        await load();
    }

    connectedIds: list[str] = [jid(c) for c in connections];

    <div>
        <Link to="/">Back to people</Link>
        {person and <div>
            <h1>{person.name}</h1>

            <h2>Profile</h2>
            <form onSubmit={saveProfile}>
                <input placeholder="Headline" value={headline}
                    onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                <input placeholder="Skills (comma separated)" value={skillsText}
                    onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                <input placeholder="Company" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <button type="submit">Save</button>
            </form>

            <h2>Write a post</h2>
            <form onSubmit={writePost}>
                <input placeholder="What's on your mind?" value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
            </form>

            <h2>Connections ({len(connections)})</h2>
            <ul>
                {[<li key={jid(c)}><Link to={"/people/" + jid(c)}>{c.name}</Link></li> for c in connections]}
            </ul>

            <h2>People you may know</h2>
            <ul>
                {[
                    <li key={jid(s.person)}>
                        <Link to={"/people/" + jid(s.person)}>{s.person.name}</Link>
                        {" — "}{s.mutual}{" mutual connections"}
                        <button onClick={lambda { connectTo(jid(s.person)); }}>Connect</button>
                    </li>
                    for s in suggestions
                ]}
            </ul>

            <h2>Connect with someone else</h2>
            <select value={connectTarget} onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                <option value="">Select a person</option>
                {[
                    <option key={jid(o)} value={jid(o)}>{o.name}</option>
                    for o in allPeople
                    if jid(o) != personId and jid(o) not in connectedIds
                ]}
            </select>
            <button onClick={lambda { if connectTarget { connectTo(connectTarget); } }}>Connect</button>

            <h2>Feed</h2>
            <ul>
                {[
                    <li key={item.post_id}>
                        <strong>{item.author_name}</strong>: {item.text}
                    </li>
                    for item in feed
                ]}
            </ul>
        </div>}
    </div>
}
