import from "@jac/runtime" { Link, useParams }
import from server.network {
    Person, Post,
    get_person, my_person, update_my_person,
    connect_people, connections_of, suggestions_for, feed_for,
    create_post, posts_of
}

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        me: Person | None = None,
        connections: list[Person] = [],
        suggestions: list[Person] = [],
        feed: list[Post] = [],
        myPosts: list[Post] = [],
        loading: bool = True,
        editing: bool = False,
        headline: str = "",
        company: str = "",
        skillsText: str = "",
        postText: str = "",
        notice: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        loading = True;
        person = await get_person(personId);
        me = await my_person();
        connections = await connections_of(personId);
        suggestions = await suggestions_for(personId);
        if person is not None and me is not None and jid(person) == jid(me) {
            feed = await feed_for(personId);
            myPosts = await posts_of(personId);
            headline = person.headline;
            company = person.company;
            skillsText = ", ".join(person.skills);
        }
        loading = False;
    }

    def isMe -> bool {
        return person is not None and me is not None and jid(person) == jid(me);
    }

    def alreadyConnected(otherId: str) -> bool {
        for c in connections {
            if jid(c) == otherId {
                return True;
            }
        }
        return False;
    }

    async def doConnect(otherId: str) {
        ok: bool = False;
        ok = await connect_people(otherId);
        if ok {
            notice = "Connected!";
            await load();
        }
    }

    async def saveProfile(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip() != ""];
        await update_my_person(headline.strip(), company.strip(), skills);
        editing = False;
        await load();
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        if postText.strip() == "" {
            return;
        }
        await create_post(postText);
        postText = "";
        await load();
    }

    <div>
        {loading and <p>Loading...</p>}
        {(not loading and person is None) and <p>Person not found.</p>}
        {(not loading and person is not None) and <div style={{"display": "grid", "gap": "24px", "maxWidth": "720px"}}>
            <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                {not editing and <div>
                    <h1 style={{"margin": "0 0 4px 0"}}>{person.name}</h1>
                    <div style={{"color": "#555"}}>{person.headline}</div>
                    <div style={{"color": "#888"}}>{person.company}</div>
                    <div style={{"marginTop": "10px"}}>
                        {[<span key={s} style={{"display": "inline-block", "background": "#eef", "borderRadius": "6px", "padding": "2px 8px", "marginRight": "6px", "fontSize": "0.85em"}}>{s}</span> for s in person.skills]}
                    </div>
                    {isMe() and <button style={{"marginTop": "14px", "padding": "6px 14px"}} onClick={lambda { editing = True; }}>Edit profile</button>}
                    {(not isMe() and me is not None and not alreadyConnected(jid(me))) and
                        <button style={{"marginTop": "14px", "padding": "6px 14px"}} onClick={lambda { doConnect(personId); }}>Connect</button>}
                    {(not isMe() and me is not None and alreadyConnected(jid(me))) and <p style={{"color": "#2a7"}}>Connected</p>}
                </div>}
                {editing and <form onSubmit={saveProfile}>
                    <input placeholder="Headline" value={headline}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                        onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                    <input placeholder="Company" value={company}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                        onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                    <input placeholder="Skills, comma separated" value={skillsText}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "12px"}}
                        onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                    <button type="submit" style={{"padding": "6px 14px", "marginRight": "8px"}}>Save</button>
                    <button type="button" style={{"padding": "6px 14px"}} onClick={lambda { editing = False; }}>Cancel</button>
                </form>}
                {notice and <p style={{"color": "#2a7"}}>{notice}</p>}
            </div>

            {isMe() and <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                <h2 style={{"marginTop": "0"}}>Write a post</h2>
                <form onSubmit={submitPost}>
                    <textarea placeholder="Share something with your network..." value={postText}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "8px", "minHeight": "70px"}}
                        onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                    <button type="submit" style={{"padding": "6px 14px"}}>Post</button>
                </form>
                {len(myPosts) > 0 and <div style={{"marginTop": "16px"}}>
                    <h3>My posts</h3>
                    {[<p key={jid(p)} style={{"borderTop": "1px solid #eee", "paddingTop": "8px"}}>{p.text}</p> for p in myPosts]}
                </div>}
            </div>}

            <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                <h2 style={{"marginTop": "0"}}>Connections ({len(connections)})</h2>
                {len(connections) == 0 and <p style={{"color": "#888"}}>No connections yet.</p>}
                <div style={{"display": "grid", "gap": "8px"}}>
                    {[
                        <Link key={jid(c)} to={"/people/" + jid(c)} style={{"color": "inherit", "textDecoration": "none", "border": "1px solid #eee", "borderRadius": "8px", "padding": "8px 12px"}}>
                            <strong>{c.name}</strong> — {c.headline}
                        </Link>
                        for c in connections
                    ]}
                </div>
            </div>

            <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                <h2 style={{"marginTop": "0"}}>People you might know</h2>
                {len(suggestions) == 0 and <p style={{"color": "#888"}}>No suggestions right now.</p>}
                <div style={{"display": "grid", "gap": "8px"}}>
                    {[
                        <div key={jid(s)} style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "border": "1px solid #eee", "borderRadius": "8px", "padding": "8px 12px"}}>
                            <Link to={"/people/" + jid(s)} style={{"color": "inherit", "textDecoration": "none"}}>
                                <strong>{s.name}</strong> — {s.headline}
                            </Link>
                            {me is not None and <button style={{"padding": "4px 10px"}} onClick={lambda { doConnect(jid(s)); }}>Connect</button>}
                        </div>
                        for s in suggestions
                    ]}
                </div>
            </div>

            {isMe() and <div style={{"border": "1px solid #ddd", "borderRadius": "12px", "padding": "20px"}}>
                <h2 style={{"marginTop": "0"}}>Your feed</h2>
                {len(feed) == 0 and <p style={{"color": "#888"}}>No posts yet from your connections.</p>}
                {[<p key={jid(p)} style={{"borderTop": "1px solid #eee", "paddingTop": "8px"}}>{p.text}</p> for p in feed]}
            </div>}
        </div>}
    </div>
}
