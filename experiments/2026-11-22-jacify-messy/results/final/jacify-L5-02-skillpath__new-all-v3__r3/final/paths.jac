"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

import from catalog { Topic, TopicSummary, Requires, to_summaries, find_topic, find_topic_by_name }

glob MAX_DEPTH: int = 50;

def needed(start: Topic, depth: int) -> dict[Topic, int] {
    # Every topic `start` needs within `depth` steps, with the step it was first reached at.
    seen: dict[Topic, int] = {start: 0};
    queue: list[Topic] = [start];
    i = 0;
    while i < len(queue) {
        current = queue[i];
        i += 1;
        if seen[current] >= depth { continue; }
        for nxt in [current ->:Requires:->] {
            if nxt not in seen {
                seen[nxt] = seen[current] + 1;
                queue.append(nxt);
            }
        }
    }
    del seen[start];
    return seen;
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None or jid(topic) == jid(first) { return False; }
    if len([edge topic ->:Requires:-> first]) > 0 { return False; }
    # A loop: the topic it would need already needs it, directly or through others.
    if topic in needed(first, MAX_DEPTH) { return False; }
    topic +>:Requires:+> first;
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None { return False; }
    if len([edge topic ->:Requires:-> first]) == 0 { return False; }
    del [edge topic ->:Requires:-> first];
    return True;
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None or depth < 1 { return []; }
    found = list(needed(topic, min(depth, MAX_DEPTH)).keys());
    ordered = sorted(found, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [t.name for t in ordered];
}

def:protect study_order(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None { return []; }
    all_needed = needed(topic, MAX_DEPTH);
    todo: list[Topic] = [t for t in all_needed if not t.learned];
    if not topic.learned and topic not in todo {
        todo.append(topic);
    }
    waiting: dict[Topic, list[Topic]] = {};
    for t in todo {
        deps: list[Topic] = [r for r in [t ->:Requires:->] if r in todo];
        waiting[t] = deps;
    }
    order: list[str] = [];
    while waiting {
        free = [t for (t, deps) in waiting.items() if not deps];
        nxt = min(free, key=lambda (t: Topic) -> str { return t.name.lower(); });
        order.append(nxt.name);
        del waiting[nxt];
        for deps in waiting.values() {
            if nxt in deps { deps.remove(nxt); }
        }
    }
    return order;
}

def:protect related(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None { return []; }
    shared: dict[Topic, int] = {};
    for other in [root -->][?:Topic] {
        if jid(other) == jid(topic) { continue; }
        common = len(set(topic.tags) & set(other.tags));
        if common > 0 { shared[other] = common; }
    }
    ordered = sorted(shared.keys(), key=lambda (t: Topic) -> tuple[int, str] { return (-shared[t], t.name.lower()); });
    return [t.name for t in ordered];
}

def:protect ready -> list[TopicSummary] {
    topics = [root -->][?:Topic];
    learned_ids = set([jid(t) for t in topics if t.learned]);
    out = [
        t for t in topics
        if not t.learned and all([jid(r) in learned_ids for r in [t ->:Requires:->]])
    ];
    return to_summaries(out);
}

def:pub needs_first(topic: str) -> list[str] {
    row = find_topic_by_name(topic);
    if row is None { return []; }
    return [t.name for t in to_summaries([row ->:Requires:->])];
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";
sem needs_first.topic = "The name of the topic.";
