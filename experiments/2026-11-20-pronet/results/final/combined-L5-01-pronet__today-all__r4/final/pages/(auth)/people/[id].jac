import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonSummary, PersonView, get_person, connect, set_job, remove_person, suggestions, list_people }
import from feed { PostView, add_post, feed }

def:pub PersonDetailPage -> JsxPage {
    has person: PersonView | None = None,
        suggested: list[str] = [],
        feed_items: list[PostView] = [],
        connect_name: str = "",
        connect_error: str = "",
        company: str = "",
        job_title: str = "",
        post_text: str = "";

    params = useParams();
    person_id = params["id"];
    nav = useNavigate();

    async def load_all {
        p: PersonView | None = None;
        s: list[str] = [];
        f: list[PostView] = [];
        p = await get_person(person_id);
        s = await suggestions(person_id);
        f = await feed(person_id);
        person = p;
        suggested = s;
        feed_items = f;
    }

    can with entry {
        load_all();
    }

    async def handle_connect {
        lowered = connect_name.strip().lower();
        people: list[PersonSummary] = [];
        people = await list_people();
        target: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == lowered {
                target = p;
            }
        }
        if target is None {
            connect_error = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(person_id, target.id);
        if not ok {
            connect_error = "No such person";
            return;
        }
        connect_error = "";
        connect_name = "";
        await load_all();
    }

    async def handle_save_job {
        ok: bool = False;
        ok = await set_job(person_id, company, job_title);
        if ok {
            company = "";
            job_title = "";
            await load_all();
        }
    }

    async def handle_post {
        ok: bool = False;
        ok = await add_post(person_id, post_text);
        if ok {
            post_text = "";
            await load_all();
        }
    }

    async def handle_remove {
        await remove_person(person_id);
        nav("/people");
    }

    if person is None {
        return <div><Link to="/people">All people</Link></div>;
    }

    skills_text = ", ".join(person.skills) if len(person.skills) > 0 else "none";
    works_text = f"{person.title} at {person.company}" if person.company != "" else "none";
    suggested_text = ", ".join(suggested) if len(suggested) > 0 else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{person.name}</h1>
        <p>{person.headline}</p>
        <p>Skills: {skills_text}</p>
        <p>Works at: {works_text}</p>
        <h2>Connections</h2>
        <ul>
            {[
                <li key={c.id}><a href={f"/people/{c.id}"}>{c.name}</a></li> for c in person.connections
            ]}
        </ul>
        <p>Suggested: {suggested_text}</p>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_connect(); }}>
            <input
                placeholder="Connect with"
                value={connect_name}
                onChange={lambda (e: ChangeEvent) { connect_name = e.target.value; }}
            />
            <button type="submit">Connect</button>
        </form>
        {connect_error and <p>{connect_error}</p>}
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_save_job(); }}>
            <input
                placeholder="Company"
                value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}
            />
            <input
                placeholder="Job title"
                value={job_title}
                onChange={lambda (e: ChangeEvent) { job_title = e.target.value; }}
            />
            <button type="submit">Save job</button>
        </form>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handle_post(); }}>
            <input
                placeholder="Write a post"
                value={post_text}
                onChange={lambda (e: ChangeEvent) { post_text = e.target.value; }}
            />
            <button type="submit">Post</button>
        </form>
        <h2>Feed</h2>
        <ul>
            {[
                <li key={i}>{f"{item.author}: {item.text}"}</li> for (i, item) in enumerate(feed_items)
            ]}
        </ul>
        <button onClick={handle_remove}>Remove person</button>
    </div>
}
