import ai;
import from catalog { TopicSummary, TopicView, Resource, add_topic, list_topics, get_topic, remove_topic,
                      set_learned, add_resource, tagged }
import from paths { add_prerequisite, remove_prerequisite, prerequisites, study_order, related, ready }
import from ai { Plan, study_plan, ask, needs_first }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
