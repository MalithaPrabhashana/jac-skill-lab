"""Topics, their tags, progress and resources for the logged-in user."""

obj Resource {
    has title: str,
        url: str;
}

obj TopicSummary {
    has id: str,
        name: str,
        learned: bool = False;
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

node Topic {
    has name: str,
        name_key: str,
        summary: str = "",
        hours: int = 0,
        learned: bool = False,
        tags: list[str] = [],
        resources: list[Resource] = [];
}

edge Requires: Topic --> Topic {}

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
        if t.name_key == key {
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
    return out;
}

def to_summary(topic: Topic) -> TopicSummary {
    return TopicSummary(id=jid(topic), name=topic.name, learned=topic.learned);
}

def to_summaries(topics: list[Topic]) -> list[TopicSummary] {
    ordered = sorted(topics, key=lambda (t: Topic) { t.name.lower(); });
    return [to_summary(t) for t in ordered];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    if not clean or hours < 0 or find_by_name(clean) is not None {
        return None;
    }
    topic = root ++> Topic(
        name=clean,
        name_key=clean.lower(),
        summary=summary.strip(),
        hours=hours,
        tags=clean_tags(tags),
    );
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
    return TopicView(
        id=jid(topic),
        name=topic.name,
        summary=topic.summary,
        hours=topic.hours,
        tags=sorted(topic.tags),
        learned=topic.learned,
        requires=to_summaries(requires),
        unlocks=to_summaries(unlocks),
        resources=topic.resources,
    );
}

def:protect remove_topic(topic_id: str) -> bool {
    topic = find_topic(topic_id);
    if topic is None {
        return False;
    }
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
    topic.resources.append(Resource(title=t, url=u));
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    wanted = tag.strip().lower();
    out: list[Topic] = [];
    for t in [root -->][?:Topic] {
        if wanted in t.tags {
            out.append(t);
        }
    }
    return to_summaries(out);
}
