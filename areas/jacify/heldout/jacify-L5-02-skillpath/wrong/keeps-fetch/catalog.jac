"""Topics on the user's root: Requires edges to what they need first, Tagged edges to shared tags."""

obj Resource {
    has title: str = "",
        url: str = "";
}

node Topic {
    has name: str,
        summary: str,
        hours: int,
        learned: bool = False,
        resources: list[Resource] = [];
}

node Tag {
    has name: str;
}

# topic ->:Requires:-> the topic it needs first
edge Requires: Topic --> Topic {}

edge Tagged: Topic --> Tag {}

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

def name_key(t: Topic) -> str {
    return t.name.lower();
}

def summaries(topics: list[Topic]) -> list[TopicSummary] {
    return [TopicSummary(id=jid(t), name=t.name, learned=t.learned) for t in sorted(topics, key=name_key)];
}

def needs(t: Topic) -> list[Topic] {
    return [t ->:Requires:->][?:Topic];
}

def tags_of(t: Topic) -> list[Tag] {
    return [t ->:Tagged:->][?:Tag];
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    if clean == "" or hours < 0 or find_by_name(clean) is not None {
        return None;
    }
    made = root ++> Topic(name=clean, summary=summary.strip(), hours=hours);
    known: dict[str, Tag] = {g.name: g for g in [root -->][?:Tag]};
    for raw in tags {
        k = raw.strip().lower();
        if k == "" or k in [g.name for g in tags_of(made)] {
            continue;
        }
        if k not in known {
            known[k] = root ++> Tag(name=k);
        }
        made +>:Tagged:+> known[k];
    }
    return TopicSummary(id=jid(made), name=clean, learned=False);
}

def:protect list_topics -> list[TopicSummary] {
    return summaries([root -->][?:Topic]);
}

def:protect get_topic(topic_id: str) -> TopicView | None {
    t = find_topic(topic_id);
    if t is None {
        return None;
    }
    return TopicView(
        id=topic_id, name=t.name, summary=t.summary, hours=t.hours,
        tags=sorted([g.name for g in tags_of(t)]), learned=t.learned, requires=summaries(needs(t)),
        unlocks=summaries([t <-:Requires:<-][?:Topic]), resources=list(t.resources)
    );
}

def:protect remove_topic(topic_id: str) -> bool {
    t = find_topic(topic_id);
    if t is None {
        return False;
    }
    del t;
    return True;
}

def:protect set_learned(topic_id: str, learned: bool) -> bool {
    t = find_topic(topic_id);
    if t is None {
        return False;
    }
    t.learned = learned;
    return True;
}

def:protect add_resource(topic_id: str, title: str, url: str) -> bool {
    t = find_topic(topic_id);
    clean_title = title.strip();
    clean_url = url.strip();
    if t is None or clean_title == "" or clean_url == "" {
        return False;
    }
    t.resources = t.resources + [Resource(title=clean_title, url=clean_url)];
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    k = tag.strip().lower();
    for g in [root -->][?:Tag] {
        if g.name == k {
            return summaries([g <-:Tagged:<-][?:Topic]);
        }
    }
    return [];
}
