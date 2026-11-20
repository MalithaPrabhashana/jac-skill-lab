"""Pronet - /people/<id>."""

import from "@jac/runtime" { Link, useParams, useNavigate }
import from store {
    PersonView, PersonSummary,
    get_person, list_people, connect, set_job, remove_person, suggestions
}
import from feed { PostView, add_post, feed }
import from ....components.NavBar { NavBar }

def:pub PersonPage() -> JsxPage {
    has person_id: str = "";
    has view: PersonView | None = None;
    has suggested: list[str] = [];
    has posts: list[PostView] = [];
    has connect_name: str = "";
    has connect_error: str = "";
    has job_company: str = "";
    has job_title: str = "";
    has post_text: str = "";

    params = useParams();
    nav = useNavigate();
    current_id = params["id"];

    async def load_all() {
        v: PersonView | None = None;
        s: list[str] = [];
        f: list[PostView] = [];
        v = await get_person(current_id);
        s = await suggestions(current_id);
        f = await feed(current_id);
        person_id = current_id;
        view = v;
        suggested = s;
        posts = f;
    }

    can with entry {
        load_all();
    }

    def handle_connect_name(e: ChangeEvent) {
        connect_name = e.target.value;
    }

    def handle_job_company(e: ChangeEvent) {
        job_company = e.target.value;
    }

    def handle_job_title(e: ChangeEvent) {
        job_title = e.target.value;
    }

    def handle_post_text(e: ChangeEvent) {
        post_text = e.target.value;
    }

    async def handle_connect() {
        people: list[PersonSummary] = [];
        target: PersonSummary | None = None;
        people = await list_people();
        target_name = connect_name.strip().lower();
        for p in people {
            if p.name.lower() == target_name {
                target = p;
            }
        }
        if target is None {
            connect_error = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(current_id, target.id);
        if not ok {
            connect_error = "No such person";
            return;
        }
        connect_error = "";
        connect_name = "";
        await load_all();
    }

    async def handle_save_job() {
        ok: bool = False;
        ok = await set_job(current_id, job_company, job_title);
        if ok {
            job_company = "";
            job_title = "";
            await load_all();
        }
    }

    async def handle_post() {
        ok: bool = False;
        ok = await add_post(current_id, post_text);
        if ok {
            post_text = "";
            await load_all();
        }
    }

    async def handle_remove() {
        await remove_person(current_id);
        nav("/people");
    }

    if view is None {
        return <div><NavBar /><Link to="/people">All people</Link></div>;
    }

    skills_text = ", ".join(view.skills) if len(view.skills) > 0 else "none";
    works_text = f"{view.title} at {view.company}" if view.company != "" else "none";
    suggested_text = ", ".join(suggested) if len(suggested) > 0 else "none";

    <div>
        <NavBar />
        <Link to="/people">All people</Link>
        <h1>{view.name}</h1>
        <p>{view.headline}</p>
        <p>Skills: {skills_text}</p>
        <p>Works at: {works_text}</p>

        <h2>Connections</h2>
        <ul>
            {[
                <li key={c.id}><Link to={f"/people/{c.id}"}>{c.name}</Link></li>
                for c in view.connections
            ]}
        </ul>
        <p>Suggested: {suggested_text}</p>

        <div>
            <input placeholder="Connect with" value={connect_name} onChange={handle_connect_name} />
            <button onClick={handle_connect}>Connect</button>
            {connect_error and <p>{connect_error}</p>}
        </div>

        <div>
            <input placeholder="Company" value={job_company} onChange={handle_job_company} />
            <input placeholder="Job title" value={job_title} onChange={handle_job_title} />
            <button onClick={handle_save_job}>Save job</button>
        </div>

        <div>
            <input placeholder="Write a post" value={post_text} onChange={handle_post_text} />
            <button onClick={handle_post}>Post</button>
        </div>

        <h2>Feed</h2>
        <ul>
            {[
                <li key={idx}>{f"{post.author}: {post.text}"}</li>
                for (idx, post) in enumerate(posts)
            ]}
        </ul>

        <button onClick={handle_remove}>Remove person</button>
    </div>
}
