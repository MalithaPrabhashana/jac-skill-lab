import from "@jac/runtime" { Link, useParams }
import from server.models { Person }
import from server.network {
    get_person, set_employer, connect_people, get_connections,
    suggest_people, add_post, get_feed, list_people, FeedItem
}

def:pub PersonPage -> JsxPage {
    has found: bool = True,
        personName: str = "",
        headline: str = "",
        skillsList: list[str] = [],
        connections: list[Person] = [],
        suggestions: list[Person] = [],
        feed: list[FeedItem] = [],
        others: list[Person] = [],
        company: str = "",
        title: str = "",
        postText: str = "",
        connectTarget: str = "",
        error: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        p: Person | None = None;
        p = await get_person(personId);
        if p is None {
            found = False;
            return;
        }
        found = True;
        personName = p.name;
        headline = p.headline;
        skillsList = p.skills;
        company = p.company;
        title = p.title;
        connections = await get_connections(personId);
        suggestions = await suggest_people(personId);
        feed = await get_feed(personId);
        all_people: list[Person] = await list_people();
        conn_ids: list[str] = [jid(c) for c in connections];
        others = [pp for pp in all_people if jid(pp) != personId and jid(pp) not in conn_ids];
    }

    async def saveEmployer(e: FormEvent) {
        e.preventDefault();
        await set_employer(person_id=personId, company=company, title=title);
        await load();
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        if not postText.strip() {
            error = "Write something first";
            return;
        }
        error = "";
        await add_post(person_id=personId, text=postText);
        postText = "";
        await load();
    }

    async def connectTo(targetId: str) {
        await connect_people(a_id=personId, b_id=targetId);
        connectTarget = "";
        await load();
    }

    <div>
        <Link to="/">Back to people</Link>
        {not found and <p>Person not found.</p>}
        {found and <div>
            <h1>{personName}</h1>
            <p>{headline}</p>
            <p>Skills: {", ".join(skillsList)}</p>

            <h2>Employer</h2>
            <form onSubmit={saveEmployer} className="card">
                <input placeholder="Company" value={company}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <button type="submit">Save</button>
            </form>
            {company and <p>Currently: {title} at {company}</p>}

            <h2>Write a post as {personName}</h2>
            <form onSubmit={submitPost} className="card">
                <textarea placeholder="Share an update..." value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
            </form>
            {error and <p className="error">{error}</p>}

            <h2>Connections ({len(connections)})</h2>
            <ul>
                {[
                    <li key={jid(c)}><Link to={"/people/" + jid(c)}>{c.name}</Link> — {c.headline}</li>
                    for c in connections
                ]}
            </ul>
            {len(connections) == 0 and <p>No connections yet.</p>}

            <h2>People you may know</h2>
            <ul>
                {[
                    <li key={jid(s)}>
                        <Link to={"/people/" + jid(s)}>{s.name}</Link> — {s.headline}
                        <button onClick={lambda { connectTo(jid(s)); }}>Connect</button>
                    </li>
                    for s in suggestions
                ]}
            </ul>
            {len(suggestions) == 0 and <p>No suggestions right now.</p>}

            <h2>Connect to someone else</h2>
            <select value={connectTarget} onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                <option value="">Choose a person</option>
                {[<option key={jid(o)} value={jid(o)}>{o.name}</option> for o in others]}
            </select>
            <button onClick={lambda {
                if connectTarget { connectTo(connectTarget); }
            }}>Connect</button>

            <h2>Feed</h2>
            <ul>
                {[
                    <li key={f.author_id + "-" + str(f.created_at)} className="card">
                        <strong>{f.author_name}</strong> · {f.created_at_display}
                        <p>{f.text}</p>
                    </li>
                    for f in feed
                ]}
            </ul>
            {len(feed) == 0 and <p>No posts from connections yet.</p>}
        </div>}
    </div>
}
