import from "@jac/runtime" { Link, useParams }
import from models.person { Person, SuggestionItem, FeedItem, get_person, update_person, connect_people, get_connections, get_suggestions, set_works_at, get_company_for, add_post, get_feed, list_people }

def:pub PersonPage -> JsxPage {
    has person: Person | None = None,
        headline: str = "",
        skillsText: str = "",
        saveError: str = "",
        company: str = "",
        companyInput: str = "",
        connections: list[Person] = [],
        suggestions: list[SuggestionItem] = [],
        feed: list[FeedItem] = [],
        allPeople: list[Person] = [],
        connectTarget: str = "",
        postText: str = "";

    params = useParams();
    personId: str = params["id"];

    can with [personId] entry { load(); }

    async def load {
        person = await get_person(personId);
        if person is None { return; }
        headline = person.headline;
        skillsText = ", ".join(person.skills);
        company = await get_company_for(personId);
        companyInput = company;
        connections = await get_connections(personId);
        suggestions = await get_suggestions(personId);
        feed = await get_feed(personId);
        people: list[Person] = await list_people();
        connectedIds: list[str] = [jid(c) for c in connections];
        allPeople = [pp for pp in people if jid(pp) != personId and jid(pp) not in connectedIds];
    }

    async def saveProfile(e: FormEvent) {
        e.preventDefault();
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip()];
        ok: bool = False;
        ok = await update_person(personId, headline, skills);
        if not ok {
            saveError = "Could not save";
            return;
        }
        saveError = "";
        await load();
    }

    async def saveCompany(e: FormEvent) {
        e.preventDefault();
        await set_works_at(personId, companyInput);
        await load();
    }

    async def doConnect(targetId: str) {
        if not targetId { return; }
        await connect_people(personId, targetId);
        connectTarget = "";
        await load();
    }

    async def submitPost(e: FormEvent) {
        e.preventDefault();
        if not postText.strip() { return; }
        await add_post(personId, postText);
        postText = "";
        await load();
    }

    <div>
        <Link to="/">Home</Link>
        {person and <div>
            <h1>{person.name}</h1>

            <section>
                <h2>Profile</h2>
                <form onSubmit={saveProfile}>
                    <input placeholder="Headline" value={headline}
                        onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                    <input placeholder="Skills (comma separated)" value={skillsText}
                        onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                    <button type="submit">Save</button>
                </form>
                {saveError and <p>{saveError}</p>}
            </section>

            <section>
                <h2>Works at</h2>
                <p>{company if company else "Not set"}</p>
                <form onSubmit={saveCompany}>
                    <input placeholder="Company" value={companyInput}
                        onChange={lambda (e: ChangeEvent) { companyInput = e.target.value; }}/>
                    <button type="submit">Save</button>
                </form>
            </section>

            <section>
                <h2>Write a post</h2>
                <form onSubmit={submitPost}>
                    <input placeholder="Share an update..." value={postText}
                        onChange={lambda (e: ChangeEvent) { postText = e.target.value; }}/>
                    <button type="submit">Post</button>
                </form>
            </section>

            <section>
                <h2>Connections ({len(connections)})</h2>
                <ul>
                    {[
                        <li key={jid(c)}>
                            <Link to={"/people/" + jid(c)}>{c.name}</Link> - {c.headline}
                        </li>
                        for c in connections
                    ]}
                </ul>
            </section>

            <section>
                <h2>Connect with someone</h2>
                <select value={connectTarget}
                    onChange={lambda (e: ChangeEvent) { connectTarget = e.target.value; }}>
                    <option value="">Choose a person</option>
                    {[
                        <option key={jid(pp)} value={jid(pp)}>{pp.name}</option>
                        for pp in allPeople
                    ]}
                </select>
                <button onClick={lambda { doConnect(connectTarget); }}>Connect</button>
            </section>

            <section>
                <h2>People you may know</h2>
                <ul>
                    {[
                        <li key={s.id}>
                            {s.name} - {s.headline} ({s.mutual} mutual connections)
                            <button onClick={lambda { doConnect(s.id); }}>Connect</button>
                        </li>
                        for s in suggestions
                    ]}
                </ul>
            </section>

            <section>
                <h2>Feed</h2>
                <ul>
                    {[
                        <li key={item.author_id + "-" + str(item.ts)}>
                            <strong>{item.author_name}</strong>: {item.text}
                        </li>
                        for item in feed
                    ]}
                </ul>
            </section>
        </div>}
    </div>
}
