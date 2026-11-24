"""The original PathService over the graph, through the topic repository."""

import from catalog { Topic, Requires, Tagged, TopicSummary, TopicRepository, name_key, to_summary_dtos }

obj PathService {
    has repo: TopicRepository = TopicRepository();

    def needed(start: Topic, depth: int) -> list[Topic] {
        found: list[Topic] = [];
        frontier: list[Topic] = [start];
        step = 0;
        while frontier and step < depth {
            nxt: list[Topic] = [];
            for t in frontier {
                for q in self.repo.requires_of(t) {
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

    def add_prerequisite(topic_id: str, requires_id: str) -> bool {
        t = self.repo.find(topic_id);
        first = self.repo.find(requires_id);
        if t is None or first is None or topic_id == requires_id or first in self.repo.requires_of(t) {
            return False;
        }
        if t in self.needed(first, len([root -->])) {
            return False;
        }
        t +>:Requires:+> first;
        return True;
    }

    def remove_prerequisite(topic_id: str, requires_id: str) -> bool {
        t = self.repo.find(topic_id);
        first = self.repo.find(requires_id);
        if t is None or first is None or first not in self.repo.requires_of(t) {
            return False;
        }
        del [edge t ->:Requires:-> first];
        return True;
    }

    def prerequisites(topic_id: str, depth: int) -> list[str] {
        t = self.repo.find(topic_id);
        if t is None or depth < 1 {
            return [];
        }
        return [q.name for q in sorted(self.needed(t, depth), key=name_key)];
    }

    def study_order(topic_id: str) -> list[str] {
        t = self.repo.find(topic_id);
        if t is None {
            return [];
        }
        todo = [q for q in self.needed(t, len([root -->])) + [t] if not q.learned];
        order: list[Topic] = [];
        while len(order) < len(todo) {
            free = [
                q for q in todo
                if q not in order and all(n in order or n not in todo for n in self.repo.requires_of(q))
            ];
            order.append(sorted(free, key=name_key)[0]);
        }
        return [q.name for q in order];
    }

    def related(topic_id: str) -> list[str] {
        t = self.repo.find(topic_id);
        if t is None {
            return [];
        }
        shared: dict[str, int] = {};
        names: dict[str, str] = {};
        for g in self.repo.tags_of(t) {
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

    def ready -> list[TopicSummary] {
        return to_summary_dtos(
            [
                t for t in self.repo.all_topics()
                if not t.learned and all(q.learned for q in self.repo.requires_of(t))
            ]
        );
    }

    def needs_first(topic: str) -> list[str] {
        t = self.repo.by_name(topic);
        if t is None {
            return [];
        }
        return [q.name for q in sorted(self.repo.requires_of(t), key=name_key)];
    }
}

def:protect add_prerequisite(topic_id: str, requires_id: str) -> bool {
    return PathService().add_prerequisite(topic_id, requires_id);
}

def:protect remove_prerequisite(topic_id: str, requires_id: str) -> bool {
    return PathService().remove_prerequisite(topic_id, requires_id);
}

def:protect prerequisites(topic_id: str, depth: int) -> list[str] {
    return PathService().prerequisites(topic_id, depth);
}

def:protect study_order(topic_id: str) -> list[str] {
    return PathService().study_order(topic_id);
}

def:protect related(topic_id: str) -> list[str] {
    return PathService().related(topic_id);
}

def:protect ready -> list[TopicSummary] {
    return PathService().ready();
}
