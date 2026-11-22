"""Topics, their tags, progress and resources for the logged-in user."""

obj Resource {
    has title: str;
    has url: str;
}

node Topic {
    has name: str;
    has name_key: str;
    has summary: str = "";
    has hours: int = 0;
    has tags: list[str] = [];
    has learned: bool = False;
    has resources: list[Resource] = [];
}

edge Requires: Topic --> Topic {}

obj TopicSummary {
    has id: str;
    has name: str;
    has learned: bool = False;
}

obj TopicView {
    has id: str;
    has name: str;
    has summary: str;
    has hours: int;
    has tags: list[str] = [];
    has learned: bool = False;
    has requires: list[TopicSummary] = [];
    has unlocks: list[TopicSummary] = [];
    has resources: list[Resource] = [];
}

def find_topic(topic_id: str) -> Topic | None {
    for t in [root -->][?:Topic] {
        if jid(t) == topic_id {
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

def to_summary(t: Topic) -> TopicSummary {
    return TopicSummary(id=jid(t), name=t.name, learned=t.learned);
}

def to_summaries(topics: list[Topic]) -> list[TopicSummary] {
    ordered = sorted(topics, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [to_summary(t) for t in ordered];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    key = clean.lower();
    if not clean or hours < 0 {
        return None;
    }
    for t in [root -->][?:Topic] {
        if t.name_key == key {
            return None;
        }
    }
    topic = root ++> Topic(name=clean, name_key=key, summary=summary.strip(), hours=hours, tags=clean_tags(tags));
    return to_summary(topic);
}

def:protect list_topics() -> list[TopicSummary] {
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
    topic.resources.append(Resource(title=t, url=u));
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    want = tag.strip().lower();
    found: list[Topic] = [];
    for t in [root -->][?:Topic] {
        if want in t.tags {
            found.append(t);
        }
    }
    return to_summaries(found);
}
