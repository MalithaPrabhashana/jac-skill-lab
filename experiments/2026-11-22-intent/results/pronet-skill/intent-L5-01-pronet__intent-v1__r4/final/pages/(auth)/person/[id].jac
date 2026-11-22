import from "@jac/runtime" { Link, useParams }
import from network.models { Person, Post, JobOpening, Suggestion, FeedItem, FitRating }
import from network.people {
    list_people, get_person_detail, update_profile, update_employer,
    connect_people, list_connections, suggestions, feed, add_post, own_posts
}
import from network.openings { list_jobs }
import from network.ai { rate_person_for_job }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        allPeople: list[Person] = [],
        connections: list[Person] = [],
        suggested: list[Suggestion] = [],
        feedItems: list[FeedItem] = [],
        myPosts: list[Post] = [],
        jobs: list[JobOpening] = [],
        notFound: bool = False,

        editHeadline: str = "",
        editSkillsCsv: str = "",
        editCompany: str = "",
        editTitle: str = "",

        connectTarget: str = "",
        connectError: str = "",

        postContent: str = "",

        selectedJobId: str = "",
        rating: FitRating | None = None,
        rating_loading: bool = False;

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person_detail(personId);
        if person is None {
            notFound = True;
            return;
        }
        notFound = False;
        editHeadline = person.headline;
        editSkillsCsv = ", ".join(person.skills);
        editCompany = person.company;
        editTitle = person.title;
        allPeople = await list_people();
        connections = await list_connections(personId);
        suggested = await suggestions(personId);
        feedItems = await feed(personId);
        myPosts = await own_posts(personId);
        jobs = await list_jobs();
        rating = None;
    }

    async def saveProfile(e: FormEvent) {
        e.preventDefault();
        await update_profile(personId, editHeadline, editSkillsCsv);
        await load();
    }

    async def saveEmployer(e: FormEvent) {
        e.preventDefault();
        await update_employer(personId, editCompany, editTitle);
        await load();
    }

    async def doConnect(otherId: str) {
        ok: bool = False;
        ok = await connect_people(personId, otherId);
        if not ok {
            connectError = "Could not connect.";
            return;
        }
        connectError = "";
        connectTarget = "";
        await load();
    }

    async def connectSubmit(e: FormEvent) {
        e.preventDefault();
        if not connectTarget {
            return;
        }
        await doConnect(connectTarget);
    }

    async def postSubmit(e: FormEvent) {
        e.preventDefault();
        made: Post | None = None;
        made = await add_post(personId, postContent);
        if made is None {
            return;
        }
        postContent = "";
        await load();
    }

    async def rateFit {
        if not selectedJobId {
            return;
        }
        rating_loading = True;
        rating = None;
        rating = await rate_person_for_job(personId, selectedJobId);
        rating_loading = False;
    }

    connectedIds = [jid(c) for c in connections];
    connectable = [p for p in allPeople if jid(p) != personId and jid(p) not in connectedIds];

    <div>
        <Link to="/">Back to everyone</Link>
        {notFound and <p>That person doesn't exist.</p>}
        {person and <div>
            <h1>{person.name}</h1>
            <p>{person.headline}</p>
            <p>{"Works at " + person.company + " as " + person.title if person.company else "No employer on record."}</p>
            <p>Skills: {", ".join(person.skills) if person.skills else "none listed"}</p>

            <section>
                <h2>Edit profile</h2>
                <form onSubmit={saveProfile}>
                    <input placeholder="Headline" value={editHeadline}
                        onChange={lambda (e: ChangeEvent) { editHeadline = e.target.value; }}/>
                    <input placeholder="Skills (comma separated)" value={editSkillsCsv}
                        onChange={lambda (e: ChangeEvent) { editSkillsCsv = e.target.value; }}/>
                    <button type="submit">Save profile</button>
                </form>
            </section>

            <section>
                <h2>Where they work</h2>
                <form onSubmit={saveEmployer}>
                    <input placeholder="Company" value={editCompany}
                        onChange={lambda (e: ChangeEvent) { editCompany = e.target.value; }}/>
                    <input placeholder="Job title" value={editTitle}
                        onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                    <button type="submit">Save employer</button>
                </form>
            </section>

            <section>
                <h2>Connections ({len(connections)})</h2>
                <ul>
                    {[
                        <li key={jid(c)}><Link to={"/person/" + jid(c)}>{c.name}</Link></li>
                        for c in connections
                    ]}
                </ul>
                {not connections and <p>No connections yet.</p>}

                <h3>Connect to someone</h3>
                <form onSubmit={connectSubmit}>
                    <select value={connectTarget}
                        onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                        <option value="">Choose a person</option>
                        {[
                            <option key={jid(p)} value={jid(p)}>{p.name}</option>
                            for p in connectable
                        ]}
                    </select>
                    <button type="submit">Connect</button>
                </form>
                {connectError and <p>{connectError}</p>}
            </section>

            <section>
                <h2>People they might know</h2>
                <ul>
                    {[
                        <li key={s.id}>
                            <Link to={"/person/" + s.id}>{s.name}</Link>
                            {s.headline and " — " + s.headline}
                            {" (" + str(s.mutual) + " mutual connection" + ("s" if s.mutual != 1 else "") + ")"}
                            <button onClick={lambda { doConnect(s.id); }}>Connect</button>
                        </li>
                        for s in suggested
                    ]}
                </ul>
                {not suggested and <p>No suggestions right now.</p>}
            </section>

            <section>
                <h2>Write a post</h2>
                <form onSubmit={postSubmit}>
                    <input placeholder={"Share something as " + person.name} value={postContent}
                        onChange={lambda (e: ChangeEvent) { postContent = e.target.value; }}/>
                    <button type="submit">Post</button>
                </form>
                <h3>Their posts</h3>
                <ul>
                    {[<li key={jid(post)}>{post.content}</li> for post in myPosts]}
                </ul>
                {not myPosts and <p>No posts yet.</p>}
            </section>

            <section>
                <h2>Feed (from connections)</h2>
                <ul>
                    {[
                        <li key={item.author + "-" + str(item.ts)}><strong>{item.author}</strong>: {item.content}</li>
                        for item in feedItems
                    ]}
                </ul>
                {not feedItems and <p>No posts from connections yet.</p>}
            </section>

            <section>
                <h2>How well do they fit a job?</h2>
                <select value={selectedJobId}
                    onChange={lambda (e: ChangeEvent) { selectedJobId = e.target.value; }}>
                    <option value="">Choose a job opening</option>
                    {[
                        <option key={jid(j)} value={jid(j)}>{j.title + " at " + j.company}</option>
                        for j in jobs
                    ]}
                </select>
                <button onClick={lambda { rateFit(); }} disabled={rating_loading}>
                    {"Rating..." if rating_loading else "Rate fit"}
                </button>
                {rating and <p>Score: {str(rating.score)}/100 — {rating.explanation}</p>}
            </section>
        </div>}
    </div>
}
