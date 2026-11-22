import from "@jac/runtime" { Link, useParams }
import from store { Person, Post, get_person, update_person, connectable_people, connect_people, add_post }
import from queries { Suggestion, connections, suggestions, feed }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        notFound: bool = False,
        conns: list[Person] = [],
        sugg: list[Suggestion] = [],
        posts: list[Post] = [],
        candidates: list[Person] = [],
        editHeadline: str = "",
        editSkills: str = "",
        editCompany: str = "",
        editTitle: str = "",
        postText: str = "",
        connectTarget: str = "",
        connectError: str = "";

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
        editSkills = ", ".join(person.skills);
        editCompany = person.company;
        editTitle = person.job_title;
        conns = await connections(personId);
        sugg = await suggestions(personId);
        posts = await feed(personId);
        candidates = await connectable_people(personId);
    }

    async def saveProfile(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in editSkills.split(",") if s.strip()];
        await update_person(personId, editHeadline, skills, editCompany, editTitle);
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
            connectError = "Could not connect";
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
            return;
        }
        postText = "";
        await load();
    }

    <div>
        <Link to="/">Back to home</Link>
        {notFound and <p>Person not found.</p>}
        {person and <div>
            <h1>{person.name}</h1>
            <p>{person.headline}</p>
            <p>{person.job_title} at {person.company}</p>
            <p>Skills: {", ".join(person.skills)}</p>

            <h2>Edit profile</h2>
            <form onSubmit={saveProfile}>
                <input placeholder="Headline" value={editHeadline}
                    onChange={lambda (e: ChangeEvent) { editHeadline = e.target.value; }}/>
                <input placeholder="Skills (comma separated)" value={editSkills}
                    onChange={lambda (e: ChangeEvent) { editSkills = e.target.value; }}/>
                <input placeholder="Company" value={editCompany}
                    onChange={lambda (e: ChangeEvent) { editCompany = e.target.value; }}/>
                <input placeholder="Job title" value={editTitle}
                    onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                <button type="submit">Save</button>
            </form>

            <h2>Connections ({len(conns)})</h2>
            <ul>
                {[
                    <li key={jid(c)}><Link to={"/people/" + jid(c)}>{c.name}</Link> — {c.headline}</li>
                    for c in conns
                ]}
            </ul>

            <h2>Connect to someone</h2>
            <form onSubmit={doConnect}>
                <select value={connectTarget}
                    onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                    <option value="">Choose a person</option>
                    {[<option key={jid(c)} value={jid(c)}>{c.name}</option> for c in candidates]}
                </select>
                <button type="submit">Connect</button>
            </form>
            {connectError and <p>{connectError}</p>}

            <h2>People you may know</h2>
            <ul>
                {[
                    <li key={s.person_id}>
                        <Link to={"/people/" + s.person_id}>{s.name}</Link> — {s.headline}
                        {" ("}{s.mutual}{" mutual connections)"}
                    </li>
                    for s in sugg
                ]}
            </ul>

            <h2>Write a post</h2>
            <form onSubmit={submitPost}>
                <input placeholder="What's new?" value={postText}
                    onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                <button type="submit">Post</button>
            </form>

            <h2>Feed</h2>
            <ul>
                {[
                    <li key={jid(p)}><b>{p.author_name}</b>: {p.content}</li>
                    for p in posts
                ]}
            </ul>
        </div>}
    </div>
}
