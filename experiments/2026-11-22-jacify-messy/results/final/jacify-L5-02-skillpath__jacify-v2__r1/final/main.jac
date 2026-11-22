import from catalog { add_topic, list_topics, get_topic, remove_topic, set_learned, add_resource, tagged }
import from paths { add_prerequisite, remove_prerequisite, prerequisites, study_order, related, ready }
import from ai { study_plan, ask }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
