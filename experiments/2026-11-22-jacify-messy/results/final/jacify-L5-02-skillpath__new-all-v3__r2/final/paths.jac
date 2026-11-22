"""What comes first, in what order, what is related, for the logged-in user's topics."""

import from catalog { Topic, Requires, TopicSummary, find_topic, to_summaries }

glob MAX_DEPTH: int = 50;

def needed(start: Topic, depth: int) -> dict[str, Topic] {
    # Every topic `start` needs within `depth` steps (not including `start` itself).
    start_id = jid(start);
    seen_depth: dict[str, int] = {};
    seen_depth[start_id] = 0;
    found: dict[str, Topic] = {};
    queue: list[Topic] = [start];
    i: int = 0;
    while i < len(queue) {
        current = queue[i];
        i += 1;
        cid = jid(current);
        if seen_depth[cid] >= depth {
            continue;
        }
        for nxt in [current ->:Requires:->] {
            nid = jid(nxt);
            if nid not in seen_depth {
                seen_depth[nid] = seen_depth[cid] + 1;
                found[nid] = nxt;
                queue.append(nxt);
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
    if first in [topic ->:Requires:->] {
        return False;
    }
    if jid(topic) in needed(first, MAX_DEPTH) {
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
    if first not in [topic ->:Requires:->] {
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
    for tid in found {
        t = found[tid];
        if not t.learned {
            todo[tid] = t;
        }
    }
    waiting: dict[str, list[str]] = {};
    for tid in todo {
        deps: list[str] = [];
        for req in [todo[tid] ->:Requires:->] {
            rid = jid(req);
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
    shared: dict[str, int] = {};
    names: dict[str, str] = {};
    for other in [root -->][?:Topic] {
        oid = jid(other);
        if oid == jid(topic) {
            continue;
        }
        overlap = len([tg for tg in topic.tags if tg in other.tags]);
        if overlap > 0 {
            shared[oid] = overlap;
            names[oid] = other.name;
        }
    }
    ids = list(shared.keys());
    ids = sorted(ids, key=lambda (tid: str) -> str { return names[tid].lower(); });
    ids = sorted(ids, key=lambda (tid: str) -> int { return -shared[tid]; });
    return [names[tid] for tid in ids];
}

def:protect ready -> list[TopicSummary] {
    topics = [root -->][?:Topic];
    learned_ids = [jid(t) for t in topics if t.learned];
    out: list[Topic] = [];
    for t in topics {
        if t.learned {
            continue;
        }
        all_learned = True;
        for r in [t ->:Requires:->] {
            if jid(r) not in learned_ids {
                all_learned = False;
            }
        }
        if all_learned {
            out.append(t);
        }
    }
    return to_summaries(out);
}
