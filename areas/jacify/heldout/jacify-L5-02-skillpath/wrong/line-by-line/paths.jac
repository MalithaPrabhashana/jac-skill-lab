"""Prerequisite questions over the prerequisites table, translated from the Python service."""

import from catalog { TopicSummary, q, row, many, needs_ids, lower_name, summaries, owner }

def needed(start: int, depth: int) -> list[int] {
    found: list[int] = [];
    frontier: list[int] = [start];
    step = 0;
    while len(frontier) > 0 and step < depth {
        nxt: list[int] = [];
        for t in frontier {
            for r in needs_ids(t) {
                if r != start and r not in found {
                    found.append(r);
                    nxt.append(r);
                }
            }
        }
        frontier = nxt;
        step += 1;
    }
    return found;
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    a = row(topic_id);
    b = row(requires_id);
    if a is None or b is None or a[0] == b[0] or b[0] in needs_ids(a[0]) {
        return False;
    }
    if a[0] in needed(b[0], 10000) {
        return False;
    }
    q("INSERT INTO prerequisites (topic_id, requires_id) VALUES (?, ?)", (a[0], b[0]));
    return True;
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    a = row(topic_id);
    b = row(requires_id);
    if a is None or b is None or b[0] not in needs_ids(a[0]) {
        return False;
    }
    q("DELETE FROM prerequisites WHERE topic_id = ? AND requires_id = ?", (a[0], b[0]));
    return True;
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    r = row(topic_id);
    if r is None or depth < 1 {
        return [];
    }
    return [x[1] for x in sorted(many(needed(r[0], depth)), key=lower_name)];
}

def:protect study_order(topic_id: str) -> list[str] {
    r = row(topic_id);
    if r is None {
        return [];
    }
    todo = [x for x in many(needed(r[0], 10000) + [r[0]]) if not x[2]];
    ids = [x[0] for x in todo];
    order: list[any] = [];
    while len(order) < len(todo) {
        done = [x[0] for x in order];
        free = [x for x in todo if x[0] not in done and all(n in done or n not in ids for n in needs_ids(x[0]))];
        order.append(sorted(free, key=lower_name)[0]);
    }
    return [x[1] for x in order];
}

def:protect related(topic_id: str) -> list[str] {
    r = row(topic_id);
    if r is None {
        return [];
    }
    rows = q(
        "SELECT o.topic_id, COUNT(*) FROM topic_tags m JOIN topic_tags o ON o.tag = m.tag JOIN topics t ON t.id = o.topic_id WHERE m.topic_id = ? AND o.topic_id != ? AND t.owner = ? GROUP BY o.topic_id",
        (r[0], r[0], owner())
    );
    shared: dict[int, int] = {x[0]: x[1] for x in rows};
    names: dict[int, str] = {x[0]: x[1] for x in many(list(shared.keys()))};
    ranked = sorted([(-shared[k], names[k].lower(), names[k]) for k in shared.keys()]);
    return [t[2] for t in ranked];
}

def:protect ready -> list[TopicSummary] {
    rows = q("SELECT id, name, learned FROM topics WHERE owner = ?", (owner(),));
    learned = [x[0] for x in rows if x[2]];
    return summaries([x for x in rows if not x[2] and all(n in learned for n in needs_ids(x[0]))]);
}
