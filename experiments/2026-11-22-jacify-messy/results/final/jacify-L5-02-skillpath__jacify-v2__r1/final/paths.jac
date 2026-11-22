"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

import from catalog { Topic, Requires, TopicSummary, find_topic, find_by_name, to_summaries }

glob MAX_DEPTH: int = 50;

def _has_edge(topic: Topic, first: Topic) -> bool {
    return len([topic ->:Requires:-> first]) > 0;
}

def _needed(start: Topic, depth: int) -> dict[str, Topic] {
    # Every topic `start` needs within `depth` steps (not including `start`).
    seen: dict[str, int] = {};
    nodes: dict[str, Topic] = {};
    seen[jid(start)] = 0;
    queue: list[Topic] = [start];
    while len(queue) > 0 {
        current = queue.pop(0);
        if seen[jid(current)] >= depth {
            continue;
        }
        for nxt in [current ->:Requires:->] {
            nid = jid(nxt);
            if nid not in seen {
                seen[nid] = seen[jid(current)] + 1;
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
    if _has_edge(topic, first) {
        return False;
    }
    # A loop: the topic it would need already needs it, directly or through others.
    if jid(topic) in _needed(first, MAX_DEPTH) {
        return False;
    }
    topic +>:Requires():+> first;
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    topic = find_topic(topic_id);
    first = find_topic(requires_id);
    if topic is None or first is None or not _has_edge(topic, first) {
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
    found = _needed(topic, min(depth, MAX_DEPTH));
    names = [t.name for t in found.values()];
    return sorted(names, key=lambda (n: str) { n.lower(); });
}

def:protect study_order(topic_id: str) -> list[str] {
    topic = find_topic(topic_id);
    if topic is None {
        return [];
    }
    needed = _needed(topic, MAX_DEPTH);
    needed[jid(topic)] = topic;
    todo: dict[str, Topic] = {};
    for tid in needed {
        t = needed[tid];
        if not t.learned {
            todo[tid] = t;
        }
    }
    waiting: dict[str, list[str]] = {};
    for tid in todo {
        deps: list[str] = [];
        for r in [todo[tid] ->:Requires:->] {
            rid = jid(r);
            if rid in todo {
                deps.append(rid);
            }
        }
        waiting[tid] = deps;
    }
    order: list[str] = [];
    while len(waiting) > 0 {
        free: list[str] = [];
        for tid in waiting {
            if len(waiting[tid]) == 0 {
                free.append(tid);
            }
        }
        nxt = min(free, key=lambda (tid: str) { (todo[tid].name.lower(), todo[tid].name); });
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
        if jid(other) == jid(topic) {
            continue;
        }
        count = 0;
        for tag in topic.tags {
            if tag in other.tags {
                count += 1;
            }
        }
        if count > 0 {
            shared[jid(other)] = count;
            names[jid(other)] = other.name;
        }
    }
    ranked = sorted(shared.keys(), key=lambda (tid: str) { (-shared[tid], names[tid].lower(), names[tid]); });
    return [names[tid] for tid in ranked];
}

def:protect ready -> list[TopicSummary] {
    out: list[Topic] = [];
    for t in [root -->][?:Topic] {
        if t.learned {
            continue;
        }
        ok = True;
        for r in [t ->:Requires:->] {
            if not r.learned {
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

def needs_first(topic: str) -> list[str] {
    row = find_by_name(topic);
    if row is None {
        return [];
    }
    names = [t.name for t in [row ->:Requires:->]];
    return sorted(names, key=lambda (n: str) { n.lower(); });
}
sem needs_first = "List the names of the topics that must be learned right before a topic.";
sem needs_first.topic = "The name of the topic.";
