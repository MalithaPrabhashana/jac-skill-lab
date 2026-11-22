"""Topics, their tags, progress and resources for the logged-in user."""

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

obj Resource {
    has title: str;
    has url: str;
}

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

def find_topic_by_name(name: str) -> Topic | None {
    key = name.strip().lower();
    for t in [root -->][?:Topic] {
        if t.name_key == key {
            return t;
        }
    }
    return None;
}

def requires_of(topic: Topic) -> list[Topic] {
    return [topic ->:Requires:->];
}

def unlocks_of(topic: Topic) -> list[Topic] {
    return [topic <-:Requires:<-];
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
    ordered = sorted(topics, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [to_summary(t) for t in ordered];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    if not clean or hours < 0 or find_topic_by_name(clean) is not None {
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
    return TopicView(
        id=jid(topic),
        name=topic.name,
        summary=topic.summary,
        hours=topic.hours,
        tags=sorted(topic.tags),
        learned=topic.learned,
        requires=to_summaries(requires_of(topic)),
        unlocks=to_summaries(unlocks_of(topic)),
        resources=list(topic.resources),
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
    topic.resources = topic.resources + [Resource(title=t, url=u)];
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    key = tag.strip().lower();
    return to_summaries([t for t in [root -->][?:Topic] if key in t.tags]);
}
