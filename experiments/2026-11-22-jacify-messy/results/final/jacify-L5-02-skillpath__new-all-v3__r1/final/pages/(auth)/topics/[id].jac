import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog { TopicView, TopicSummary, Resource, get_topic, remove_topic, set_learned, add_resource, list_topics }
import from paths { add_prerequisite, prerequisites, study_order, related }
import from ai { Plan, study_plan }
import from components.topic_list { TopicList }
import from components.tag_links { TagLinks }
import from components.name_line { NameLine }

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
        view = await get_topic(topicId);
        near = await prerequisites(topicId, 2);
        order = await study_order(topicId);
        relatedNames = await related(topicId);
        plan = None;
        planMissing = False;
    }

    async def toggleLearned {
        if view is None {
            return;
        }
        await set_learned(topicId, not view.learned);
        await load();
    }

    async def addPrereq(e: FormEvent) {
        e.preventDefault();
        all: list[TopicSummary] = [];
        all = await list_topics();
        wanted = prereqTarget.strip().lower();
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
        prereqTarget = "";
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

    async def makePlan {
        plan = None;
        planMissing = False;
        result: Plan | None = None;
        result = await study_plan(topicId);
        plan = result;
        planMissing = result is None;
    }

    async def doRemove {
        await remove_topic(topicId);
        nav("/topics");
    }

    learned: bool = view is not None and view.learned;
    nameText: str = view.name if view is not None else "";
    summaryText: str = view.summary if view is not None else "";
    hoursText: str = str(view.hours) if view is not None else "0";
    tagsList: list[str] = view.tags if view is not None else [];
    requiresList: list[TopicSummary] = view.requires if view is not None else [];
    unlocksList: list[TopicSummary] = view.unlocks if view is not None else [];
    resourcesList: list[Resource] = view.resources if view is not None else [];
    statusText: str = "Status: " + ("learned" if learned else "not learned");
    toggleLabel: str = "Mark not learned" if learned else "Mark learned";
    hasPlan: bool = plan is not None;
    planHoursText: str = str(plan.hours) if plan is not None else "0";
    planSessions: list[str] = plan.sessions if plan is not None else [];

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{nameText}</h1>
        <p>{summaryText}</p>
        <p>{"Hours: " + hoursText}</p>
        <TagLinks tags={tagsList}/>
        <p>{statusText}</p>
        <button onClick={lambda { toggleLearned(); }}>{toggleLabel}</button>
        <h2>Requires</h2>
        <TopicList topics={requiresList}/>
        <form onSubmit={addPrereq}>
            <input placeholder="Requires" value={prereqTarget}
                onChange={lambda (e: ChangeEvent) { prereqTarget = e.target.value; }}/>
            <button type="submit">Add prerequisite</button>
        </form>
        {prereqError and <p>{prereqError}</p>}
        <h2>Unlocks</h2>
        <TopicList topics={unlocksList}/>
        <NameLine label="Within two steps" names={near}/>
        <NameLine label="Study order" names={order}/>
        <NameLine label="Related" names={relatedNames}/>
        <h2>Resources</h2>
        <ul>
            {[
                <li key={str(i)}>
                    <a href={resourcesList[i].url} target="_blank">{resourcesList[i].title}</a>
                </li>
                for i in range(len(resourcesList))
            ]}
        </ul>
        <form onSubmit={submitResource}>
            <input placeholder="Resource title" value={resourceTitle}
                onChange={lambda (e: ChangeEvent) { resourceTitle = e.target.value; }}/>
            <input placeholder="Resource URL" value={resourceUrl}
                onChange={lambda (e: ChangeEvent) { resourceUrl = e.target.value; }}/>
            <button type="submit">Add resource</button>
        </form>
        {resourceError and <p>{resourceError}</p>}
        <button onClick={lambda { makePlan(); }}>Plan study</button>
        {planMissing and <p>No plan</p>}
        {hasPlan and <div>
            <p>{"Plan hours: " + planHoursText}</p>
            <ol>
                {[<li key={str(i)}>{planSessions[i]}</li> for i in range(len(planSessions))]}
            </ol>
        </div>}
        <button onClick={lambda { doRemove(); }}>Remove topic</button>
    </div>
}
