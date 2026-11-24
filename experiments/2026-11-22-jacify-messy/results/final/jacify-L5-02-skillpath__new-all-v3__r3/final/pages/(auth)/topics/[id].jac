import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog { TopicSummary, TopicView, get_topic, remove_topic, set_learned, add_resource, list_topics }
import from paths { prerequisites, study_order, related, add_prerequisite }
import from ai { Plan, study_plan }
import from components { TopicListView, NameLineView, TagLinksView, ResourceListView }

def:pub TopicPage -> JsxPage {
    has view: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        relatedTopics: list[str] = [],
        prereqTarget: str = "",
        prereqError: str = "",
        resourceTitle: str = "",
        resourceUrl: str = "",
        resourceError: str = "",
        plan: Plan | None = None,
        planMissing: bool = False;

    params = useParams();
    topicId: str = params["id"];
    nav = useNavigate();

    can with [topicId] entry { load(); }

    async def load {
        view = await get_topic(topicId);
        near = await prerequisites(topicId, 2);
        order = await study_order(topicId);
        relatedTopics = await related(topicId);
    }

    async def findByName(name: str) -> TopicSummary | None {
        wanted = name.strip().lower();
        all_topics: list[TopicSummary] = [];
        all_topics = await list_topics();
        for t in all_topics {
            if t.name.lower() == wanted { return t; }
        }
        return None;
    }

    async def addPrereq(e: FormEvent) {
        e.preventDefault();
        target: TopicSummary | None = None;
        target = await findByName(prereqTarget);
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

    async def toggleLearned {
        if view is None { return; }
        await set_learned(topicId, not view.learned);
        await load();
    }

    async def addResourceSubmit(e: FormEvent) {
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

    async def removeTopic {
        await remove_topic(topicId);
        nav("/topics");
    }

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.summary if view else ""}</p>
        <p>{f"Hours: {view.hours if view else 0}"}</p>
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
        <NameLineView label="Related" names={relatedTopics}/>
        <h2>Resources</h2>
        <ResourceListView resources={view.resources if view else []}/>
        <form onSubmit={addResourceSubmit}>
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
            <p>{f"Plan hours: {plan.hours}"}</p>
            <ol>
                {[<li key={i}>{s}</li> for (i, s) in enumerate(plan.sessions)]}
            </ol>
        </div>}
        <button onClick={lambda { removeTopic(); }}>Remove topic</button>
    </div>
}
