import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog { TopicSummary, TopicView, add_resource, get_topic, list_topics, remove_topic, set_learned }
import from paths { add_prerequisite, prerequisites, related, study_order }
import from ai { Plan, study_plan }
import from components.topic_list { TopicList }

glob NEAR_DEPTH: int = 2;

def name_line(label: str, names: list[str]) -> str {
    return label + ": " + (", ".join(names) if len(names) > 0 else "none");
}

def:pub TopicPage -> JsxPage {
    has view: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        relatedNames: list[str] = [],
        plan: Plan | None = None,
        planMissing: bool = False,
        prereqError: str = "",
        resourceError: str = "",
        requiresName: str = "",
        resourceTitle: str = "",
        resourceUrl: str = "";

    params = useParams();
    topicId: str = params["id"];
    nav = useNavigate();

    can with [topicId] entry { load(); }

    async def load {
        view = await get_topic(topicId);
        near = await prerequisites(topicId, NEAR_DEPTH);
        order = await study_order(topicId);
        relatedNames = await related(topicId);
    }

    async def doToggleLearned {
        current: bool = view.learned if view else False;
        await set_learned(topicId, not current);
        await load();
    }

    async def submitPrerequisite(e: FormEvent) {
        e.preventDefault();
        all: list[TopicSummary] = [];
        all = await list_topics();
        wanted = requiresName.strip().lower();
        target: TopicSummary | None = None;
        for t in all {
            if t.name.lower() == wanted {
                target = t;
                break;
            }
        }
        if target is None {
            prereqError = "No such topic";
            return;
        }
        ok: bool = False;
        ok = await add_prerequisite(topicId, target.id);
        if not ok {
            prereqError = "Could not add prerequisite";
            return;
        }
        prereqError = "";
        requiresName = "";
        await load();
    }

    async def submitResource(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await add_resource(topicId, resourceTitle, resourceUrl);
        if not ok {
            resourceError = "Could not add resource";
            return;
        }
        resourceError = "";
        resourceTitle = "";
        resourceUrl = "";
        await load();
    }

    async def doMakePlan {
        made: Plan | None = None;
        made = await study_plan(topicId);
        plan = made;
        planMissing = made is None;
    }

    async def doRemoveTopic {
        await remove_topic(topicId);
        nav("/topics");
    }

    viewTags: list[str] = view.tags if view else [];
    viewRequires: list[TopicSummary] = view.requires if view else [];
    viewUnlocks: list[TopicSummary] = view.unlocks if view else [];
    viewResources = view.resources if view else [];
    learned: bool = view.learned if view else False;

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.summary if view else ""}</p>
        <p>{"Hours: " + str(view.hours if view else 0)}</p>
        <p>
            {"Tags: "}
            {"none" if len(viewTags) == 0 else [
                <span key={viewTags[i]}>
                    {", " if i > 0 else ""}
                    <Link to={"/tags/" + viewTags[i]}>{viewTags[i]}</Link>
                </span>
                for i in range(len(viewTags))
            ]}
        </p>
        <p>{"Status: " + ("learned" if learned else "not learned")}</p>
        <button onClick={lambda { doToggleLearned(); }}>
            {"Mark not learned" if learned else "Mark learned"}
        </button>
        <h2>Requires</h2>
        <TopicList topics={viewRequires}/>
        <form onSubmit={submitPrerequisite}>
            <input value={requiresName} placeholder="Requires"
                onChange={lambda (e: ChangeEvent) { requiresName = e.target.value; }}/>
            <button type="submit">Add prerequisite</button>
        </form>
        {prereqError and <p>{prereqError}</p>}
        <h2>Unlocks</h2>
        <TopicList topics={viewUnlocks}/>
        <p>{name_line("Within two steps", near)}</p>
        <p>{name_line("Study order", order)}</p>
        <p>{name_line("Related", relatedNames)}</p>
        <h2>Resources</h2>
        <ul>
            {[
                <li key={i}>
                    <a href={viewResources[i].url} target="_blank" rel="noreferrer">{viewResources[i].title}</a>
                </li>
                for i in range(len(viewResources))
            ]}
        </ul>
        <form onSubmit={submitResource}>
            <input value={resourceTitle} placeholder="Resource title"
                onChange={lambda (e: ChangeEvent) { resourceTitle = e.target.value; }}/>
            <input value={resourceUrl} placeholder="Resource URL"
                onChange={lambda (e: ChangeEvent) { resourceUrl = e.target.value; }}/>
            <button type="submit">Add resource</button>
        </form>
        {resourceError and <p>{resourceError}</p>}
        <button onClick={lambda { doMakePlan(); }}>Plan study</button>
        {planMissing and <p>No plan</p>}
        {plan and <div>
            <p>{"Plan hours: " + str(plan.hours if plan else 0)}</p>
            <ol>
                {[<li key={i}>{plan.sessions[i]}</li> for i in range(len(plan.sessions) if plan else 0)]}
            </ol>
        </div>}
        <button onClick={lambda { doRemoveTopic(); }}>Remove topic</button>
    </div>
}
