import from "@jac/runtime" { Link, useParams }
import from models { Person, Suggestion, FeedItem, Post, Job, FitRating }
import from models { get_person, update_person, list_people }
import from models { connect_people, list_connections, suggest_people }
import from models { add_post, list_posts, get_feed }
import from models { list_jobs, rate_fit }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        connections: list[Person] = [],
        suggestions: list[Suggestion] = [],
        feed: list[FeedItem] = [],
        myPosts: list[Post] = [],
        allPeople: list[Person] = [],
        jobs: list[Job] = [],
        postText: str = "",
        connectTarget: str = "",
        jobTarget: str = "",
        fitResult: FitRating | None = None,
        fitLoading: bool = False,
        editing: bool = False,
        editHeadline: str = "",
        editCompany: str = "",
        editSkills: str = "",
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
        editHeadline = person.headline;
        editCompany = person.company;
        editSkills = ", ".join(person.skills);
        connections = await list_connections(personId);
        suggestions = await suggest_people(personId);
        feed = await get_feed(personId);
        myPosts = await list_posts(personId);
        allPeople = await list_people();
        jobs = await list_jobs();
        fitResult = None;
    }

    async def saveEdit(e: FormEvent) {
        e.preventDefault();
        if person is None {
            return;
        }
        skills: list[str] = [s.strip() for s in editSkills.split(",") if s.strip()];
        updated: Person | None = None;
        updated = await update_person(personId, person.name, editHeadline, editCompany, skills);
        if updated is not None {
            editing = False;
            await load();
        }
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        made: Post | None = None;
        made = await add_post(personId, postText);
        if made is not None {
            postText = "";
            await load();
        }
    }

    async def doConnect(otherId: str) {
        if not otherId {
            return;
        }
        ok: bool = False;
        ok = await connect_people(personId, otherId);
        if ok {
            connectTarget = "";
            await load();
        }
    }

    async def checkFit {
        if not jobTarget {
            return;
        }
        fitLoading = True;
        fitResult = await rate_fit(personId, jobTarget);
        fitLoading = False;
    }

    connectedIds: list[str] = [jid(c) for c in connections];
    connectable: list[Person] = [p for p in allPeople if jid(p) != personId and jid(p) not in connectedIds];

    <div>
        {notFound and <div className="card"><p>Person not found.</p><Link to="/">Back to network</Link></div>}
        {person and <div>
            <div className="card">
                <Link to="/" className="muted">&larr; Back to network</Link>
                <div className="row-flex" style={{"marginTop": "10px"}}>
                    <div className="avatar">{person.name[0].upper() if person.name else "?"}</div>
                    <div>
                        <h2 style={{"margin": "0"}}>{person.name}</h2>
                        <div className="muted">{person.headline}</div>
                        {person.company and <div className="muted">Works at {person.company}</div>}
                    </div>
                </div>
                <div style={{"marginTop": "10px"}}>
                    {[<span className="pill" key={s}>{s}</span> for s in person.skills]}
                </div>
                <button className="btn-secondary" style={{"marginTop": "12px"}}
                    onClick={lambda { editing = not editing; }}>
                    {"Cancel" if editing else "Edit profile"}
                </button>
                {editing and <form onSubmit={saveEdit} style={{"marginTop": "12px"}}>
                    <label>Headline</label>
                    <input value={editHeadline} onChange={lambda (e: ChangeEvent) { editHeadline = e.target.value; }}/>
                    <label>Company</label>
                    <input value={editCompany} onChange={lambda (e: ChangeEvent) { editCompany = e.target.value; }}/>
                    <label>Skills (comma separated)</label>
                    <input value={editSkills} onChange={lambda (e: ChangeEvent) { editSkills = e.target.value; }}/>
                    <button type="submit" className="btn">Save</button>
                </form>}
            </div>

            <div className="card">
                <h3>Write a post as {person.name}</h3>
                <form onSubmit={submitPost}>
                    <textarea rows={3} placeholder="Share an update..." value={postText}
                        onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                    <button type="submit" className="btn">Post</button>
                </form>
                {[
                    <div className="post" key={jid(p)}>
                        <div className="post-author">{person.name}</div>
                        <p className="post-text">{p.text}</p>
                    </div>
                    for p in myPosts
                ]}
            </div>

            <div className="card">
                <h3>Connections ({len(connections)})</h3>
                {len(connections) == 0 and <p className="muted">No connections yet.</p>}
                {[
                    <Link to={"/people/" + jid(c)} className="plain" key={jid(c)}>
                        <div className="person-row">
                            <div className="row-flex">
                                <div className="avatar">{c.name[0].upper() if c.name else "?"}</div>
                                <div>
                                    <div className="person-name">{c.name}</div>
                                    <div className="muted">{c.headline}</div>
                                </div>
                            </div>
                        </div>
                    </Link>
                    for c in connections
                ]}
                {len(connectable) > 0 and <div style={{"marginTop": "12px"}}>
                    <label>Connect with</label>
                    <div className="row-flex" style={{"gap": "8px"}}>
                        <select value={connectTarget} onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                            <option value="">Choose a person...</option>
                            {[<option value={jid(p)} key={jid(p)}>{p.name}</option> for p in connectable]}
                        </select>
                        <button className="btn" onClick={lambda { doConnect(connectTarget); }}>Connect</button>
                    </div>
                </div>}
            </div>

            <div className="card">
                <h3>People you may know</h3>
                {len(suggestions) == 0 and <p className="muted">No suggestions right now.</p>}
                {[
                    <div className="person-row" key={jid(s.person)}>
                        <Link to={"/people/" + jid(s.person)} className="plain">
                            <div className="row-flex">
                                <div className="avatar">{s.person.name[0].upper() if s.person.name else "?"}</div>
                                <div>
                                    <div className="person-name">{s.person.name}</div>
                                    <div className="muted">{s.mutual} mutual connection{"s" if s.mutual != 1 else ""}</div>
                                </div>
                            </div>
                        </Link>
                        <button className="btn-secondary" onClick={lambda { doConnect(jid(s.person)); }}>Connect</button>
                    </div>
                    for s in suggestions
                ]}
            </div>

            <div className="card">
                <h3>Feed</h3>
                {len(feed) == 0 and <p className="muted">No posts from connections yet.</p>}
                {[
                    <div className="post" key={jid(item.post)}>
                        <Link to={"/people/" + item.author_id} className="plain">
                            <div className="post-author">{item.author_name}</div>
                        </Link>
                        <p className="post-text">{item.post.text}</p>
                    </div>
                    for item in feed
                ]}
            </div>

            <div className="card">
                <h3>How well does {person.name} fit a job?</h3>
                <div className="row-flex" style={{"gap": "8px"}}>
                    <select value={jobTarget} onChange={lambda (e: ChangeEvent) { jobTarget = e.target.value; }}>
                        <option value="">Choose a job...</option>
                        {[<option value={jid(j)} key={jid(j)}>{j.title + " at " + j.company}</option> for j in jobs]}
                    </select>
                    <button className="btn" onClick={lambda { checkFit(); }}>Rate fit</button>
                </div>
                {fitLoading and <p className="muted">Asking the AI...</p>}
                {fitResult and <div style={{"marginTop": "10px"}}>
                    <div className="score">{fitResult.score}/100</div>
                    <p>{fitResult.rationale}</p>
                </div>}
            </div>
        </div>}
    </div>
}
