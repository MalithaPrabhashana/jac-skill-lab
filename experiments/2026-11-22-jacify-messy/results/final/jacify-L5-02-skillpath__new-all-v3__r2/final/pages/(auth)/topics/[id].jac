import from "@jac/runtime" { Link, useParams, useNavigate }
import from catalog { TopicView, get_topic, remove_topic }
import from paths { prerequisites, study_order, related }
import from components.tag_links { TagLinks }
import from components.learned_toggle { LearnedToggle }
import from components.topic_list { TopicList }
import from components.prerequisite_form { PrerequisiteForm }
import from components.name_line { NameLine }
import from components.resource_list { ResourceList }
import from components.resource_form { ResourceForm }
import from components.plan_panel { PlanPanel }

glob NEAR_DEPTH: int = 2;

def:pub TopicPage -> JsxPage {
    has view: TopicView | None = None,
        near: list[str] = [],
        order: list[str] = [],
        relatedNames: list[str] = [];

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

    async def remove {
        await remove_topic(topicId);
        nav("/topics");
    }

    <div>
        <Link to="/topics">All topics</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.summary if view else ""}</p>
        <p>{"Hours: " + str(view.hours if view else 0)}</p>
        <TagLinks tags={view.tags if view else []}/>
        <LearnedToggle topicId={topicId} learned={view.learned if view else False} onChanged={lambda { load(); }}/>
        <h2>Requires</h2>
        <TopicList topics={view.requires if view else []}/>
        <PrerequisiteForm topicId={topicId} onAdded={lambda { load(); }}/>
        <h2>Unlocks</h2>
        <TopicList topics={view.unlocks if view else []}/>
        <NameLine label="Within two steps" names={near}/>
        <NameLine label="Study order" names={order}/>
        <NameLine label="Related" names={relatedNames}/>
        <h2>Resources</h2>
        <ResourceList resources={view.resources if view else []}/>
        <ResourceForm topicId={topicId} onAdded={lambda { load(); }}/>
        <PlanPanel topicId={topicId}/>
        <button onClick={lambda { remove(); }}>Remove topic</button>
    </div>
}
