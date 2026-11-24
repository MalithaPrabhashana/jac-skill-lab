import from "@jac/runtime" { Link, useParams }
import from store {
    PersonSummary, FeedItem, Suggestion,
    get_person, update_work, list_people,
    connect_people, list_connections, suggestions,
    write_post, feed
}

def:pub PersonPage -> JsxPage {
    has person: PersonSummary | None = None,
        connections: list[PersonSummary] = [],
        suggested: list[Suggestion] = [],
        feedItems: list[FeedItem] = [],
        allPeople: list[PersonSummary] = [],
        connectedIds: list[str] = [],
        company: str = "",
        title: str = "",
        postText: str = "",
        connectTarget: str = "",
        error: str = "",
        notFound: bool = False;

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is None {
            notFound = True;
            return;
        }
        notFound = False;
        company = person.company;
        title = person.title;
        connections = await list_connections(personId);
        connectedIds = [c.id for c in connections];
        suggested = await suggestions(personId);
        feedItems = await feed(personId);
        allPeople = await list_people();
    }

    async def saveWork(e: FormEvent) {
        e.preventDefault();
        await update_work(personId, company, title);
        await load();
    }

    async def addPost(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await write_post(personId, postText);
        if not ok {
            error = "Post text is required";
            return;
        }
        error = "";
        postText = "";
        await load();
    }

    async def connectTo(otherId: str) {
        await connect_people(personId, otherId);
        await load();
    }

    async def submitConnect(e: FormEvent) {
        e.preventDefault();
        if connectTarget {
            await connectTo(connectTarget);
            connectTarget = "";
        }
    }

    <div>
        {notFound and <div>
            <p>No such person.</p>
            <Link to="/">Back to people</Link>
        </div>}

        {person and <div>
            <Link to="/">Back to people</Link>
            <h2>{person.name}</h2>
            <p>{person.headline}</p>
            {len(person.skills) > 0 and <p style={{"color": "#666"}}>Skills: {", ".join(person.skills)}</p>}
            {(person.company or person.title) and <p style={{"color": "#666"}}>Works as {person.title} at {person.company}</p>}

            <h3>Works at</h3>
            <form onSubmit={saveWork} style={{"display": "flex", "gap": "8px", "marginBottom": "24px"}}>
                <input placeholder="Company" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <button type="submit">Save</button>
            </form>

            <h3>Connections ({len(connections)})</h3>
            {len(connections) == 0 and <p>No connections yet.</p>}
            <ul>
                {[<li key={c.id}><Link to={"/people/" + c.id}>{c.name}</Link></li> for c in connections]}
            </ul>

            <h3>People you might know</h3>
            {len(suggested) == 0 and <p>No suggestions right now.</p>}
            <ul style={{"listStyle": "none", "padding": 0}}>
                {[
                    <li key={s.person_id} style={{"marginBottom": "6px"}}>
                        <Link to={"/people/" + s.person_id}>{s.name}</Link>
                        {" — "}{s.mutual} mutual connection{"s" if s.mutual != 1 else ""}
                        <button onClick={lambda { connectTo(s.person_id); }} style={{"marginLeft": "8px"}}>Connect</button>
                    </li>
                    for s in suggested
                ]}
            </ul>

            <h3>Connect to someone else</h3>
            <form onSubmit={submitConnect} style={{"display": "flex", "gap": "8px", "marginBottom": "24px"}}>
                <select value={connectTarget} onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                    <option value="">Choose a person...</option>
                    {[
                        <option key={p.id} value={p.id}>{p.name}</option>
                        for p in allPeople if p.id != personId and p.id not in connectedIds
                    ]}
                </select>
                <button type="submit">Connect</button>
            </form>

            <h3>Write a post as {person.name}</h3>
            <form onSubmit={addPost} style={{"display": "flex", "flexDirection": "column", "gap": "8px", "maxWidth": "420px", "marginBottom": "24px"}}>
                <textarea placeholder="Share an update..." value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
                {error and <p style={{"color": "red"}}>{error}</p>}
            </form>

            <h3>Feed</h3>
            {len(feedItems) == 0 and <p>No posts from connections yet.</p>}
            <ul style={{"listStyle": "none", "padding": 0}}>
                {[
                    <li key={f.post_id} style={{"border": "1px solid #ddd", "borderRadius": "6px", "padding": "10px", "marginBottom": "8px"}}>
                        <strong><Link to={"/people/" + f.author_id}>{f.author_name}</Link></strong>
                        <p>{f.text}</p>
                    </li>
                    for f in feedItems
                ]}
            </ul>
        </div>}
    </div>
}
