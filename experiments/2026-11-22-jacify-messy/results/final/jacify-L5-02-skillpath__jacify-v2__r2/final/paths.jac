"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

import from catalog { Topic, Requires, find_topic, requires_of, to_summaries }
import from catalog { TopicSummary }

glob MAX_DEPTH: int = 50;

def needed_topics(start: Topic, depth: int) -> list[Topic] {
    # Every topic `start` needs within `depth` steps (not including `start` itself).
    seen: dict[str, int] = {jid(start): 0};
    found: list[Topic] = [];
    queue: list[Topic] = [start];
    while queue {
        current = queue.pop(0);
        d = seen[jid(current)];
        if d >= depth {
            continue;
        }
        for nxt in requires_of(current) {
            nid = jid(nxt);
            if nid not in seen {
                seen[nid] = d + 1;
                queue.append(nxt);
                found.append(nxt);
            }
        }
    }
    return found;
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None or jid(topic) == jid(first) {
        return False;
    }
    if jid(first) in [jid(t) for t in requires_of(topic)] {
        return False;
    }
    # A loop: the topic it would need already needs it, directly or through others.
    if jid(topic) in [jid(t) for t in needed_topics(first, MAX_DEPTH)] {
        return False;
    }
    topic +>:Requires():+> first;
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None {
        return False;
    }
    edges = [edge topic ->:Requires:-> first];
    if not edges {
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
    found = needed_topics(topic, min(depth, MAX_DEPTH));
    ordered = sorted(found, key=lambda (t: Topic) -> str { return t.name.lower(); });
    return [t.name for t in ordered];
}

def:protect study_order(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None {
        return [];
    }
    all_topics: dict[str, Topic] = {jid(topic): topic};
    for t in needed_topics(topic, MAX_DEPTH) {
        all_topics[jid(t)] = t;
    }
    todo: dict[str, Topic] = {};
    for tid in all_topics {
        t = all_topics[tid];
        if not t.learned {
            todo[tid] = t;
        }
    }
    waiting: dict[str, list[str]] = {};
    for tid in todo {
        deps: list[str] = [];
        for r in requires_of(todo[tid]) {
            rid = jid(r);
            if rid in todo {
                deps.append(rid);
            }
        }
        waiting[tid] = deps;
    }
    order: list[str] = [];
    while waiting {
        free = [tid for tid in waiting if not waiting[tid]];
        nxt = min(free, key=lambda (tid: str) -> str { return todo[tid].name.lower(); });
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
    tags = set(topic.tags);
    if not tags {
        return [];
    }
    shared: dict[str, int] = {};
    names: dict[str, str] = {};
    for t in [root -->][?:Topic] {
        if jid(t) == jid(topic) {
            continue;
        }
        count = len(tags & set(t.tags));
        if count > 0 {
            shared[jid(t)] = count;
            names[jid(t)] = t.name;
        }
    }
    ids = list(shared.keys());
    ids = sorted(ids, key=lambda (tid: str) -> str { return names[tid].lower(); });
    ids = sorted(ids, key=lambda (tid: str) -> int { return -shared[tid]; });
    return [names[tid] for tid in ids];
}

def:protect ready -> list[TopicSummary] {
    topics = [root -->][?:Topic];
    learned_ids = set([jid(t) for t in topics if t.learned]);
    out: list[Topic] = [];
    for t in topics {
        if t.learned {
            continue;
        }
        ok = True;
        for r in requires_of(t) {
            if jid(r) not in learned_ids {
                ok = False;
                break;
            }
        }
        if ok {
            out.append(t);
        }
    }
    return to_summaries(out);
}
