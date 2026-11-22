"""Prerequisite questions, answered by the original Python data layer."""

import skillpath_store;
import from catalog { TopicSummary, owner, summary_list }

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    return bool(skillpath_store.add_prerequisite(owner(), topic_id, requires_id));
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    return bool(skillpath_store.remove_prerequisite(owner(), topic_id, requires_id));
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    got: any = skillpath_store.prerequisites(owner(), topic_id, depth);
    return list(got);
}

def:protect study_order(topic_id: str) -> list[str] {
    got: any = skillpath_store.study_order(owner(), topic_id);
    return list(got);
}

def:protect related(topic_id: str) -> list[str] {
    got: any = skillpath_store.related(owner(), topic_id);
    return list(got);
}

def:protect ready -> list[TopicSummary] {
    return summary_list(skillpath_store.ready(owner()));
}
