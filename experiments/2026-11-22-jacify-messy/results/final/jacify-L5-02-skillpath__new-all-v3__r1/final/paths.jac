"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

import from catalog { Topic, Requires, TopicSummary, find_topic, to_summaries }

# How deep the prerequisite queries may walk when asked for "everything".
glob max_depth: int = 50;

def needed_within(start: Topic, depth: int) -> list[Topic] {
    # Every topic `start` needs within `depth` steps (not including `start` itself).
    found: dict[str, Topic] = {};
    depths: dict[str, int] = {jid(start): 0};
    queue: list[Topic] = [start];
    while queue {
        current = queue.pop(0);
        cd = depths[jid(current)];
        if cd >= depth {
            continue;
        }
        for nxt in [current ->:Requires:->] {
            nid = jid(nxt);
            if nid not in depths {
                depths[nid] = cd + 1;
                found[nid] = nxt;
                queue.append(nxt);
            }
        }
    }
    return list(found.values());
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None or jid(topic) == jid(first) {
        return False;
    }
    if [edge topic ->:Requires:-> first] {
        return False;
    }
    # A loop: the topic it would need already needs it, directly or through others.
    needed_ids = [jid(n) for n in needed_within(first, max_depth)];
    if jid(topic) in needed_ids {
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
    found = needed_within(topic, min(depth, max_depth));
    names = [t.name for t in found];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}

def:protect study_order(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None {
        return [];
    }
    needed = needed_within(topic, max_depth);
    all_topics: dict[str, Topic] = {jid(topic): topic};
    for t in needed {
        all_topics[jid(t)] = t;
    }
    todo: dict[str, Topic] = {};
    for tid in all_topics.keys() {
        if not all_topics[tid].learned {
            todo[tid] = all_topics[tid];
        }
    }
    waiting: dict[str, list[str]] = {};
    for tid in todo.keys() {
        waiting[tid] = [];
    }
    for tid in todo.keys() {
        for r in [todo[tid] ->:Requires:->] {
            rid = jid(r);
            if rid in todo {
                waiting[tid].append(rid);
            }
        }
    }
    order: list[str] = [];
    while waiting {
        free = [tid for tid in waiting.keys() if not waiting[tid]];
        nxt = min(free, key=lambda (tid: str) -> tuple[str, str] { return (todo[tid].name.lower(), todo[tid].name); });
        order.append(todo[nxt].name);
        del waiting[nxt];
        for tid in waiting.keys() {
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
    shared: dict[str, int] = {};
    names: dict[str, str] = {};
    for t in [root -->][?:Topic] {
        if jid(t) == jid(topic) {
            continue;
        }
        common = [tag for tag in t.tags if tag in topic.tags];
        if common {
            shared[jid(t)] = len(common);
            names[jid(t)] = t.name;
        }
    }
    ranked = sorted(
        shared.keys(),
        key=lambda (tid: str) -> tuple[int, str, str] { return (-shared[tid], names[tid].lower(), names[tid]); }
    );
    return [names[tid] for tid in ranked];
}

def:protect ready() -> list[TopicSummary] {
    topics = [root -->][?:Topic];
    learned_ids = [jid(t) for t in topics if t.learned];
    out: list[Topic] = [];
    for t in topics {
        if t.learned {
            continue;
        }
        ok = True;
        for r in [t ->:Requires:->] {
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
