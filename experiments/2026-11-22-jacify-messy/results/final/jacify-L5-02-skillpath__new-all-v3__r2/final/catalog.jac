"""Topics, their tags, learned status and resources for the logged-in user."""

node Topic {
    has name: str,
        summary: str = "",
        hours: int = 0,
        tags: list[str] = [],
        learned: bool = False;
}

node ResourceItem {
    has title: str,
        url: str;
}

edge Requires: Topic --> Topic {}

obj TopicSummary {
    has id: str,
        name: str,
        learned: bool = False;
}

obj Resource {
    has title: str,
        url: str;
}

obj TopicView {
    has id: str,
        name: str,
        summary: str,
        hours: int,
        tags: list[str] = [],
        learned: bool = False,
        requires: list[TopicSummary] = [],
        unlocks: list[TopicSummary] = [],
        resources: list[Resource] = [];
}

def find_topic(topic_id: str) -> Topic | None {
    for t in [root -->][?:Topic] {
        if jid(t) == topic_id {
            return t;
        }
    }
    return None;
}

def find_by_name(name: str) -> Topic | None {
    key = name.strip().lower();
    for t in [root -->][?:Topic] {
        if t.name.lower() == key {
            return t;
        }
    }
    return None;
}

def clean_tags(tags: list[str]) -> list[str] {
    out: list[str] = [];
    for raw in tags {
        tag = raw.strip().lower();
        if tag and tag not in out {
            out.append(tag);
        }
    }
    return sorted(out);
}

def to_summary(t: Topic) -> TopicSummary {
    return TopicSummary(id=jid(t), name=t.name, learned=t.learned);
}

def to_summaries(topics: list[Topic]) -> list[TopicSummary] {
    ordered = sorted(topics, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [to_summary(t) for t in ordered];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    if not clean or hours < 0 or find_by_name(clean) is not None {
        return None;
    }
    topic = root ++> Topic(name=clean, summary=summary.strip(), hours=hours, tags=clean_tags(tags));
    return to_summary(topic);
}

def:protect list_topics -> list[TopicSummary] {
    return to_summaries([root -->][?:Topic]);
}

def:protect get_topic(topic_id: str) -> TopicView | None {
    topic = find_topic(topic_id);
    if topic is None {
        return None;
    }
    requires = [topic ->:Requires:->];
    unlocks = [topic <-:Requires:<-];
    resources = [Resource(title=r.title, url=r.url) for r in [topic -->][?:ResourceItem]];
    return TopicView(
        id=jid(topic),
        name=topic.name,
        summary=topic.summary,
        hours=topic.hours,
        tags=topic.tags,
        learned=topic.learned,
        requires=to_summaries(requires),
        unlocks=to_summaries(unlocks),
        resources=resources,
    );
}

def:protect remove_topic(topic_id: str) -> bool {
    topic = find_topic(topic_id);
    if topic is None {
        return False;
    }
    for r in [topic -->][?:ResourceItem] {
        del r;
    }
    del [edge topic ->:Requires:->];
    del [edge topic <-:Requires:<-];
    del topic;
    return True;
}

def:protect set_learned(topic_id: str, learned: bool) -> bool {
    topic = find_topic(topic_id);
    if topic is None {
        return False;
    }
    topic.learned = learned;
    return True;
}

def:protect add_resource(topic_id: str, title: str, url: str) -> bool {
    topic = find_topic(topic_id);
    t = title.strip();
    u = url.strip();
    if topic is None or not t or not u {
        return False;
    }
    topic ++> ResourceItem(title=t, url=u);
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    key = tag.strip().lower();
    found = [t for t in [root -->][?:Topic] if key in t.tags];
    return to_summaries(found);
}
