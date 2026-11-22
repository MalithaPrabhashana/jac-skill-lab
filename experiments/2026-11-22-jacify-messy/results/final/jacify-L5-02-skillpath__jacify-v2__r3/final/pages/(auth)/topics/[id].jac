import from "@jac/runtime" { useParams, useNavigate, Link }
import from catalog { TopicView, TopicSummary, get_topic, remove_topic, set_learned, add_resource, list_topics }
import from paths { prerequisites, study_order, related, add_prerequisite }
import from ai { Plan, study_plan }
import from components.views { TopicListView, TagLinksView, NameLineView, ResourceListView }

def:pub TopicPage -> JsxPage {
    params = useParams();
    topicId: str = params["id"];
    nav = useNavigate();

    has view: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        relatedNames: list[str] = [],
        prereqTarget: str = "",
        prereqError: str = "",
        resourceTitle: str = "",
        resourceUrl: str = "",
        resourceError: str = "",
        plan: Plan | None = None,
        planMissing: bool = False;

    can with [topicId] entry { load(); }

    async def load {
        view = None;
        near = [];
        order = [];
        relatedNames = [];
        prereqError = "";
        resourceError = "";
        plan = None;
        planMissing = False;
        view = await get_topic(topicId);
        near = await prerequisites(topicId, 2);
        order = await study_order(topicId);
        relatedNames = await related(topicId);
    }

    async def toggleLearned {
        current: bool = view.learned if view else False;
        await set_learned(topicId, not current);
        await load();
    }

    async def addPrereq(e: FormEvent) {
        e.preventDefault();
        wanted = prereqTarget.strip().lower();
        all_topics: list[TopicSummary] = await list_topics();
        target: TopicSummary | None = None;
        for t in all_topics {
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

    async def addRes(e: FormEvent) {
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
        plan = await study_plan(topicId);
        planMissing = plan is None;
    }

    async def removeThis {
        await remove_topic(topicId);
        nav("/topics");
    }

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.summary if view else ""}</p>
        <p>{"Hours: " + str(view.hours if view else 0)}</p>
        <TagLinksView tags={view.tags if view else []}/>
        <p>{"Status: " + ("learned" if view and view.learned else "not learned")}</p>
        <button onClick={lambda { toggleLearned(); }}>
            {"Mark not learned" if view and view.learned else "Mark learned"}
        </button>
        <h2>Requires</h2>
        <TopicListView topics={view.requires if view else []}/>
        <form onSubmit={addPrereq}>
            <input placeholder="Requires" value={prereqTarget}
                onChange={lambda (e: ChangeEvent) { prereqTarget = e.target.value; }}/>
            <button type="submit">Add prerequisite</button>
        </form>
        {prereqError and <p>{prereqError}</p>}
        <h2>Unlocks</h2>
        <TopicListView topics={view.unlocks if view else []}/>
        <NameLineView label="Within two steps" names={near}/>
        <NameLineView label="Study order" names={order}/>
        <NameLineView label="Related" names={relatedNames}/>
        <h2>Resources</h2>
        <ResourceListView resources={view.resources if view else []}/>
        <form onSubmit={addRes}>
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
                {[<li key={str(i)}>{plan.sessions[i]}</li> for i in range(len(plan.sessions))]}
            </ol>
        </div>}
        <button onClick={lambda { removeThis(); }}>Remove topic</button>
    </div>
}
