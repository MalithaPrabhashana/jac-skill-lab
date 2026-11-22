"""Walks over the Requires edges: what comes first, in what order, what is related, what is ready."""

import from catalog { Topic, Requires, Tagged, TopicSummary, find_topic, name_key, needs, tags_of, summaries }

# Everything `start` needs within `depth` steps along Requires edges, nearest first.
def needed(start: Topic, depth: int) -> list[Topic] {
    found: list[Topic] = [];
    frontier: list[Topic] = [start];
    step = 0;
    while frontier and step < depth {
        nxt: list[Topic] = [];
        for t in frontier {
            for q in needs(t) {
                if q != start and q not in found {
                    found.append(q);
                    nxt.append(q);
                }
            }
        }
        frontier = nxt;
        step += 1;
    }
    return found;
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    t = find_topic(topic_id);
    first = find_topic(requires_id);
    if t is None or first is None or topic_id == requires_id or first in needs(t) {
        return False;
    }
    # A loop: what it would need already needs it, directly or through others.
    if t in needed(first, len([root -->])) {
        return False;
    }
    t +>:Requires:+> first;
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    t = find_topic(topic_id);
    first = find_topic(requires_id);
    if t is None or first is None or first not in needs(t) {
        return False;
    }
    del [edge t ->:Requires:-> first];
    return True;
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    t = find_topic(topic_id);
    if t is None or depth < 1 {
        return [];
    }
    return [q.name for q in sorted(needed(t, depth), key=name_key)];
}

def:protect study_order(topic_id: str) -> list[str] {
    t = find_topic(topic_id);
    if t is None {
        return [];
    }
    todo = [q for q in needed(t, len([root -->])) + [t] if not q.learned];
    order: list[Topic] = [];
    while len(order) < len(todo) {
        free = [q for q in todo if q not in order and all(n in order or n not in todo for n in needs(q))];
        order.append(sorted(free, key=name_key)[0]);
    }
    return [q.name for q in order];
}

def:protect related(topic_id: str) -> list[str] {
    t = find_topic(topic_id);
    if t is None {
        return [];
    }
    shared: dict[str, int] = {};
    names: dict[str, str] = {};
    for g in tags_of(t) {
        for other in [g <-:Tagged:<-][?:Topic] {
            if other != t {
                oid = jid(other);
                shared[oid] = shared.get(oid, 0) + 1;
                names[oid] = other.name;
            }
        }
    }
    ranked = sorted([(-shared[k], names[k].lower(), names[k]) for k in shared.keys()]);
    return [r[2] for r in ranked];
}

def:protect ready -> list[TopicSummary] {
    return summaries(
        [t for t in [root -->][?:Topic] if not t.learned and all(q.learned for q in needs(t))]
    );
}
