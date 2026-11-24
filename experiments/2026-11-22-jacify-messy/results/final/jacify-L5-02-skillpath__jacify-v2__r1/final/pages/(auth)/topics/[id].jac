import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog { TopicView, TopicSummary, get_topic, remove_topic, set_learned, add_resource, list_topics }
import from paths { add_prerequisite, prerequisites, study_order, related }
import from ai { Plan, study_plan }
import from components.topic_list { TopicList }
import from components.tag_links { TagLinks }
import from components.name_line { NameLine }
import from components.resource_list { ResourceList }

glob NEAR_DEPTH: int = 2;

def:pub TopicPage -> JsxPage {
    has view: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        relatedNames: list[str] = [],
        plan: Plan | None = None,
        planMissing: bool = False,
        prereqTarget: str = "",
        prereqError: str = "",
        resourceTitle: str = "",
        resourceUrl: str = "",
        resourceError: str = "";

    params = useParams();
    topicId: str = params["id"];
    nav = useNavigate();

    can with [topicId] entry { load(); }

    async def load {
        view = await get_topic(topicId);
        near = await prerequisites(topicId, NEAR_DEPTH);
        order = await study_order(topicId);
        relatedNames = await related(topicId);
        plan = None;
        planMissing = False;
    }

    async def remove {
        await remove_topic(topicId);
        nav("/topics");
    }

    async def toggleLearned {
        current: bool = False;
        current = view.learned if view else False;
        await set_learned(topicId, not current);
        await load();
    }

    async def addPrerequisite(e: FormEvent) {
        e.preventDefault();
        wanted = prereqTarget.strip().lower();
        allTopics: list[TopicSummary] = [];
        allTopics = await list_topics();
        target: TopicSummary | None = None;
        for t in allTopics {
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
        prereqTarget = "";
        await load();
    }

    async def addNewResource(e: FormEvent) {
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

    async def makePlan {
        plan = None;
        planMissing = False;
        result: Plan | None = None;
        result = await study_plan(topicId);
        plan = result;
        planMissing = result is None;
    }

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.summary if view else ""}</p>
        <p>{"Hours: " + str(view.hours if view else 0)}</p>
        <TagLinks tags={view.tags if view else []}/>
        <p>{"Status: " + ("learned" if view and view.learned else "not learned")}</p>
        <button onClick={lambda { toggleLearned(); }}>
            {"Mark not learned" if view and view.learned else "Mark learned"}
        </button>
        <h2>Requires</h2>
        <TopicList topics={view.requires if view else []}/>
        <form onSubmit={addPrerequisite}>
            <input placeholder="Requires" value={prereqTarget}
                onChange={lambda (e: ChangeEvent) { prereqTarget = e.target.value; }}/>
            <button type="submit">Add prerequisite</button>
        </form>
        {prereqError and <p>{prereqError}</p>}
        <h2>Unlocks</h2>
        <TopicList topics={view.unlocks if view else []}/>
        <NameLine label="Within two steps" names={near}/>
        <NameLine label="Study order" names={order}/>
        <NameLine label="Related" names={relatedNames}/>
        <h2>Resources</h2>
        <ResourceList resources={view.resources if view else []}/>
        <form onSubmit={addNewResource}>
            <input placeholder="Resource title" value={resourceTitle}
                onChange={lambda (e: ChangeEvent) { resourceTitle = e.target.value; }}/>
            <input placeholder="Resource URL" value={resourceUrl}
                onChange={lambda (e: ChangeEvent) { resourceUrl = e.target.value; }}/>
            <button type="submit">Add resource</button>
        </form>
        {resourceError and <p>{resourceError}</p>}
        <button onClick={lambda { makePlan(); }}>Plan study</button>
        {planMissing and <p>No plan</p>}
        {plan and <div>
            <p>{"Plan hours: " + str(plan.hours)}</p>
            <ol>
                {[<li key={i}>{plan.sessions[i]}</li> for i in range(len(plan.sessions))]}
            </ol>
        </div>}
        <button onClick={lambda { remove(); }}>Remove topic</button>
    </div>
}
