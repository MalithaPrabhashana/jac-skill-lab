import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog {
    TopicSummary, TopicView, get_topic, list_topics, set_learned, add_resource, remove_topic
}
import from paths { add_prerequisite, prerequisites, study_order, related }
import from ai { Plan, study_plan }

def line(label: str, names: list[str]) -> str {
    return label + ": " + (", ".join(names) if names else "none");
}

def:pub TopicPage -> JsxPage {
    has topic: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        alike: list[str] = [],
        target: str = "",
        prereq_error: str = "",
        res_title: str = "",
        res_url: str = "",
        res_error: str = "",
        plan: Plan | None = None,
        no_plan: bool = False;

    params = useParams();
    nav = useNavigate();
    topic_id: str = params["id"];

    # Re-runs when the id changes: going from one topic's page to another reuses this component.
    can with [topic_id] entry {
        prereq_error = "";
        res_error = "";
        plan = None;
        no_plan = False;
        load();
    }

    async def load {
        topic = await get_topic(topic_id);
        near = await prerequisites(topic_id, 2);
        order = await study_order(topic_id);
        alike = await related(topic_id);
    }

    async def add_requires(e: FormEvent) {
        e.preventDefault();
        all: list[TopicSummary] = [];
        all = await list_topics();
        hits = [t for t in all if t.name.lower() == target.strip().lower()];
        if not hits {
            prereq_error = "No such topic";
            return;
        }
        ok: bool = False;
        ok = await add_prerequisite(topic_id, hits[0].id);
        if not ok {
            prereq_error = "Could not add prerequisite";
            return;
        }
        prereq_error = "";
        target = "";
        await load();
    }

    async def toggle {
        now = topic is not None and topic.learned;
        await set_learned(topic_id, not now);
        await load();
    }

    async def add_res(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await add_resource(topic_id, res_title, res_url);
        if not ok {
            res_error = "Could not add resource";
            return;
        }
        res_error = "";
        res_title = "";
        res_url = "";
        await load();
    }

    async def make_plan {
        got: Plan | None = None;
        got = await study_plan(topic_id);
        plan = got;
        no_plan = got is None;
    }

    async def remove {
        await remove_topic(topic_id);
        nav("/topics");
    }

    learned = topic.learned if topic else False;
    tag_names: list[str] = topic.tags if topic else [];

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{topic.name if topic else ""}</h1>
        <p>{topic.summary if topic else ""}</p>
        <p>{f"Hours: {topic.hours if topic else 0}"}</p>
        <p>
            {"Tags: "}
            {"none" if not tag_names else None}
            {[<span key={g}>
                {", " if i > 0 else ""}
                <Link to={f"/tags/{g}"}>{g}</Link>
            </span> for (i, g) in enumerate(tag_names)]}
        </p>
        <p>{"Status: " + ("learned" if learned else "not learned")}</p>
        <button onClick={lambda { toggle(); }}>{"Mark not learned" if learned else "Mark learned"}</button>
        <h2>Requires</h2>
        <ul>
            {[<li key={t.id}>
                <Link to={f"/topics/{t.id}"}>{t.name}</Link>
                {<span> (learned)</span> if t.learned else None}
            </li> for t in (topic.requires if topic else [])]}
        </ul>
        <form onSubmit={add_requires}>
            <input value={target} placeholder="Requires"
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }} />
            <button type="submit">Add prerequisite</button>
        </form>
        {<p>{prereq_error}</p> if prereq_error else None}
        <h2>Unlocks</h2>
        <ul>
            {[<li key={t.id}>
                <Link to={f"/topics/{t.id}"}>{t.name}</Link>
                {<span> (learned)</span> if t.learned else None}
            </li> for t in (topic.unlocks if topic else [])]}
        </ul>
        <p>{line("Within two steps", near)}</p>
        <p>{line("Study order", order)}</p>
        <p>{line("Related", alike)}</p>
        <h2>Resources</h2>
        <ul>
            {[<li key={i}><a href={r.url} target="_blank" rel="noreferrer">{r.title}</a></li>
              for (i, r) in enumerate(topic.resources if topic else [])]}
        </ul>
        <form onSubmit={add_res}>
            <input value={res_title} placeholder="Resource title"
                onChange={lambda (e: ChangeEvent) { res_title = e.target.value; }} />
            <input value={res_url} placeholder="Resource URL"
                onChange={lambda (e: ChangeEvent) { res_url = e.target.value; }} />
            <button type="submit">Add resource</button>
        </form>
        {<p>{res_error}</p> if res_error else None}
        <button onClick={lambda { make_plan(); }}>Plan study</button>
        {<p>No plan</p> if no_plan else None}
        {<div>
            <p>{f"Plan hours: {plan.hours}"}</p>
            <ol>{[<li key={i}>{s}</li> for (i, s) in enumerate(plan.sessions)]}</ol>
        </div> if plan else None}
        <button onClick={lambda { remove(); }}>Remove topic</button>
    </div>
}
