"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

import from catalog { Topic, Requires, TopicSummary, find_topic, find_by_name, to_summaries }

glob MAX_DEPTH: int = 50;

# Every topic `start` needs within `depth` steps (not including `start` itself).
def needed(start: Topic, depth: int) -> dict[str, Topic] {
    # `nodes` never holds `start`: deleting a dict entry whose value is a node
    # deletes that node from the graph, so `start` must never be put in it.
    seen: dict[str, int] = {jid(start): 0};
    nodes: dict[str, Topic] = {};
    queue: list[Topic] = [start];
    i = 0;
    while i < len(queue) {
        current = queue[i];
        i += 1;
        cur_id = jid(current);
        if seen[cur_id] >= depth {
            continue;
        }
        for nxt in [current ->:Requires:->] {
            nid = jid(nxt);
            if nid not in seen {
                seen[nid] = seen[cur_id] + 1;
                nodes[nid] = nxt;
                queue.append(nxt);
            }
        }
    }
    return nodes;
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None or jid(topic) == jid(first) {
        return False;
    }
    existing = [jid(x) for x in [topic ->:Requires:->]];
    if jid(first) in existing {
        return False;
    }
    # A loop: the topic it would need already needs it, directly or through others.
    if jid(topic) in needed(first, MAX_DEPTH) {
        return False;
    }
    topic +>:Requires:+> first;
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None {
        return False;
    }
    if not [edge topic ->:Requires:-> first] {
        return False;
    }
    del [edge topic ->:Requires:-> first];
    return True;
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None or depth < 1 {
        return [];
    }
    found = needed(topic, min(depth, MAX_DEPTH));
    names = [t.name for t in found.values()];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect study_order(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None {
        return [];
    }
    found = needed(topic, MAX_DEPTH);
    found[jid(topic)] = topic;
    todo: dict[str, Topic] = {};
    for (tid, t) in found.items() {
        if not t.learned {
            todo[tid] = t;
        }
    }
    waiting: dict[str, list[str]] = {};
    for tid in todo {
        waiting[tid] = [];
    }
    for (tid, t) in todo.items() {
        for nxt in [t ->:Requires:->] {
            nid = jid(nxt);
            if nid in todo {
                waiting[tid].append(nid);
            }
        }
    }
    order: list[str] = [];
    while waiting {
        free = [tid for tid in waiting if not waiting[tid]];
        nxt = min(free, key=lambda (tid: str) -> tuple[str, str] { return (todo[tid].name.lower(), todo[tid].name); });
        order.append(todo[nxt].name);
        del waiting[nxt];
        for tid in waiting {
            if nxt in waiting[tid] {
                waiting[tid].remove(nxt);
            }
        }
    }
    return order;
}

def:protect related(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None {
        return [];
    }
    topic_tags = set(topic.tags);
    shared: dict[str, int] = {};
    names: dict[str, str] = {};
    for other in [root -->][?:Topic] {
        if jid(other) == jid(topic) {
            continue;
        }
        overlap = len(topic_tags.intersection(set(other.tags)));
        if overlap > 0 {
            shared[jid(other)] = overlap;
            names[jid(other)] = other.name;
        }
    }
    ranked = sorted(
        shared.keys(),
        key=lambda (tid: str) -> tuple[int, str, str] { return (-shared[tid], names[tid].lower(), names[tid]); },
    );
    return [names[tid] for tid in ranked];
}

def:protect ready -> list[TopicSummary] {
    topics = [root -->][?:Topic];
    learned_ids = set([jid(t) for t in topics if t.learned]);
    out: list[Topic] = [];
    for t in topics {
        if t.learned {
            continue;
        }
        reqs = [jid(r) for r in [t ->:Requires:->]];
        if all(rid in learned_ids for rid in reqs) {
            out.append(t);
        }
    }
    return to_summaries(out);
}

def needs_first(topic: str) -> list[str] {
    row = find_by_name(topic);
    if row is None {
        return [];
    }
    found = [t.name for t in [row ->:Requires:->]];
    return sorted(found, key=lambda (n: str) -> str { return n.lower(); });
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";
sem needs_first.topic = "The name of the topic.";
