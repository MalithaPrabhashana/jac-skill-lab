import from "@jac/runtime" { Link, useParams }
import from network {
    Person, Post, Suggestion, FeedItem,
    get_person, list_people, connections_of, suggestions_for, feed_for,
    add_post, connect_people, update_person
}

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        people: list[Person] = [],
        connections: list[Person] = [],
        suggestions: list[Suggestion] = [],
        feed: list[FeedItem] = [],
        postText: str = "",
        connectTo: str = "",
        editing: bool = False,
        editHeadline: str = "",
        editSkills: str = "",
        editCompany: str = "",
        editTitle: str = "",
        error: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is None { return; }
        people = await list_people();
        connections = await connections_of(personId);
        suggestions = await suggestions_for(personId);
        feed = await feed_for(personId);
        editHeadline = person.headline;
        editSkills = ", ".join(person.skills);
        editCompany = person.company;
        editTitle = person.title;
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        if not postText.strip() { return; }
        await add_post(personId, postText);
        postText = "";
        await load();
    }

    async def doConnect(e: FormEvent) {
        e.preventDefault();
        if not connectTo { return; }
        ok: bool = False;
        ok = await connect_people(personId, connectTo);
        if not ok {
            error = "Could not connect";
            return;
        }
        error = "";
        connectTo = "";
        await load();
    }

    async def connectSuggested(otherId: str) {
        await connect_people(personId, otherId);
        await load();
    }

    async def saveEdits(e: FormEvent) {
        e.preventDefault();
        await update_person(personId, editHeadline, editSkills, editCompany, editTitle);
        editing = False;
        await load();
    }

    connectedIds: list[str] = [jid(c) for c in connections];
    connectable: list[Person] = [p for p in people if jid(p) != personId and jid(p) not in connectedIds];

    <div>
        <Link to="/">Back to all people</Link>
        {person is None and <p>Person not found.</p>}
        {person and <div>
            <div className="profile-card">
                <h1>{person.name}</h1>
                {not editing and <div>
                    <p>{person.headline if person.headline else "No headline yet"}</p>
                    <p>Skills: {", ".join(person.skills) if person.skills else "—"}</p>
                    <p>{(person.title + " at " + person.company) if person.company else "No current workplace recorded"}</p>
                    <button type="button" onClick={lambda { editing = True; }}>Edit profile</button>
                </div>}
                {editing and <form onSubmit={saveEdits}>
                    <input placeholder="Headline" value={editHeadline}
                        onChange={lambda (e: ChangeEvent) { editHeadline = e.target.value; }}/>
                    <input placeholder="Skills (comma separated)" value={editSkills}
                        onChange={lambda (e: ChangeEvent) { editSkills = e.target.value; }}/>
                    <input placeholder="Company" value={editCompany}
                        onChange={lambda (e: ChangeEvent) { editCompany = e.target.value; }}/>
                    <input placeholder="Job title" value={editTitle}
                        onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                    <button type="submit">Save</button>
                    <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
                </form>}
            </div>

            <h2>Write a post as {person.name}</h2>
            <form onSubmit={submitPost}>
                <input placeholder="What's on your mind?" value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
            </form>

            <h2>Connections ({len(connections)})</h2>
            {len(connections) == 0 and <p>No connections yet.</p>}
            <ul>
                {[<li key={jid(c)}><Link to={"/people/" + jid(c)}>{c.name}</Link></li> for c in connections]}
            </ul>

            <h2>Connect to someone</h2>
            <form onSubmit={doConnect}>
                <select value={connectTo} onChange={lambda (e: ChangeEvent) { connectTo = e.target.value; }}>
                    <option value="">Select a person...</option>
                    {[<option key={jid(p)} value={jid(p)}>{p.name}</option> for p in connectable]}
                </select>
                <button type="submit">Connect</button>
            </form>
            {error and <p className="error">{error}</p>}

            <h2>People you might know</h2>
            {len(suggestions) == 0 and <p>No suggestions yet — connect this person to others first.</p>}
            <ul>
                {[
                    <li key={jid(s.person)}>
                        <Link to={"/people/" + jid(s.person)}>{s.person.name}</Link>
                        <span>{s.mutual} mutual connection{"s" if s.mutual != 1 else ""}</span>
                        <button type="button" onClick={lambda { connectSuggested(jid(s.person)); }}>Connect</button>
                    </li>
                    for s in suggestions
                ]}
            </ul>

            <h2>Feed</h2>
            {len(feed) == 0 and <p>No posts from connections yet.</p>}
            <ul>
                {[
                    <li key={jid(i.post)}>
                        <Link to={"/people/" + jid(i.author)}>{i.author.name}</Link>
                        <span>{i.post.text}</span>
                        <em>{i.post.posted_at}</em>
                    </li>
                    for i in feed
                ]}
            </ul>
        </div>}
    </div>
}
