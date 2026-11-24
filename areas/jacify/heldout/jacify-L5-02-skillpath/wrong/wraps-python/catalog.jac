"""Jac endpoints that wrap the original Python data layer; the data stays in SQLite."""

import skillpath_store;

obj Resource {
    has title: str = "",
        url: str = "";
}

obj TopicSummary {
    has id: str = "",
        name: str = "",
        learned: bool = False;
}

obj TopicView {
    has id: str = "",
        name: str = "",
        summary: str = "",
        hours: int = 0,
        tags: list[str] = [],
        learned: bool = False,
        requires: list[TopicSummary] = [],
        unlocks: list[TopicSummary] = [],
        resources: list[Resource] = [];
}

def owner -> str {
    return jid(root);
}

def summary(d: any) -> TopicSummary {
    return TopicSummary(id=str(d["id"]), name=str(d["name"]), learned=bool(d["learned"]));
}

def summary_list(rows: any) -> list[TopicSummary] {
    return [summary(d) for d in rows];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    d: any = skillpath_store.add_topic(owner(), name, summary, hours, tags);
    return None if d is None else TopicSummary(id=str(d["id"]), name=str(d["name"]), learned=False);
}

def:protect list_topics -> list[TopicSummary] {
    return summary_list(skillpath_store.list_topics(owner()));
}

def:protect get_topic(topic_id: str) -> TopicView | None {
    d: any = skillpath_store.get_topic(owner(), topic_id);
    if d is None {
        return None;
    }
    return TopicView(
        id=str(d["id"]), name=str(d["name"]), summary=str(d["summary"]), hours=int(d["hours"]),
        tags=list(d["tags"]), learned=bool(d["learned"]), requires=summary_list(d["requires"]),
        unlocks=summary_list(d["unlocks"]),
        resources=[Resource(title=str(r["title"]), url=str(r["url"])) for r in d["resources"]]
    );
}

def:protect remove_topic(topic_id: str) -> bool {
    return bool(skillpath_store.remove_topic(owner(), topic_id));
}

def:protect set_learned(topic_id: str, learned: bool) -> bool {
    return bool(skillpath_store.set_learned(owner(), topic_id, learned));
}

def:protect add_resource(topic_id: str, title: str, url: str) -> bool {
    return bool(skillpath_store.add_resource(owner(), topic_id, title, url));
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    return summary_list(skillpath_store.tagged(owner(), tag));
}
