"""Topics on the graph, behind the original repository, service and mapper layers."""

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

# Repository: the only code that walks the graph for topics and tags.
obj TopicRepository {
    def all_topics -> list[Topic] {
        return [root -->][?:Topic];
    }

    def find(topic_id: str) -> Topic | None {
        for t in self.all_topics() {
            if jid(t) == topic_id {
                return t;
            }
        }
        return None;
    }

    def by_name(name: str) -> Topic | None {
        key = name.strip().lower();
        for t in self.all_topics() {
            if t.name.lower() == key {
                return t;
            }
        }
        return None;
    }

    def requires_of(t: Topic) -> list[Topic] {
        return [t ->:Requires:->][?:Topic];
    }

    def unlocks_of(t: Topic) -> list[Topic] {
        return [t <-:Requires:<-][?:Topic];
    }

    def tags_of(t: Topic) -> list[Tag] {
        return [t ->:Tagged:->][?:Tag];
    }

    def tag_named(name: str) -> Tag | None {
        for g in [root -->][?:Tag] {
            if g.name == name {
                return g;
            }
        }
        return None;
    }

    def get_or_create_tag(name: str) -> Tag {
        found = self.tag_named(name);
        if found is not None {
            return found;
        }
        return root ++> Tag(name=name);
    }

    def create(name: str, summary: str, hours: int) -> Topic {
        return root ++> Topic(name=name, summary=summary, hours=hours);
    }
}

# Mappers: graph nodes to the DTOs the API returns.
def name_key(t: Topic) -> str {
    return t.name.lower();
}

def to_summary_dto(t: Topic) -> TopicSummary {
    return TopicSummary(id=jid(t), name=t.name, learned=t.learned);
}

def to_summary_dtos(topics: list[Topic]) -> list[TopicSummary] {
    return [to_summary_dto(t) for t in sorted(topics, key=name_key)];
}

def to_view_dto(t: Topic, tags: list[str], requires: list[Topic], unlocks: list[Topic]) -> TopicView {
    return TopicView(
        id=jid(t), name=t.name, summary=t.summary, hours=t.hours, tags=sorted(tags),
        learned=t.learned, requires=to_summary_dtos(requires), unlocks=to_summary_dtos(unlocks),
        resources=list(t.resources)
    );
}

# Service: the business rules, as in the original TopicService.
obj TopicService {
    has repo: TopicRepository = TopicRepository();

    def add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
        clean = name.strip();
        if clean == "" or hours < 0 or self.repo.by_name(clean) is not None {
            return None;
        }
        made = self.repo.create(clean, summary.strip(), hours);
        done: list[str] = [];
        for raw in tags {
            k = raw.strip().lower();
            if k != "" and k not in done {
                made +>:Tagged:+> self.repo.get_or_create_tag(k);
                done.append(k);
            }
        }
        return to_summary_dto(made);
    }

    def list_topics -> list[TopicSummary] {
        return to_summary_dtos(self.repo.all_topics());
    }

    def get_topic(topic_id: str) -> TopicView | None {
        t = self.repo.find(topic_id);
        if t is None {
            return None;
        }
        return to_view_dto(
            t, [g.name for g in self.repo.tags_of(t)], self.repo.requires_of(t), self.repo.unlocks_of(t)
        );
    }

    def remove_topic(topic_id: str) -> bool {
        t = self.repo.find(topic_id);
        if t is None {
            return False;
        }
        del t;
        return True;
    }

    def set_learned(topic_id: str, learned: bool) -> bool {
        t = self.repo.find(topic_id);
        if t is None {
            return False;
        }
        t.learned = learned;
        return True;
    }

    def add_resource(topic_id: str, title: str, url: str) -> bool {
        t = self.repo.find(topic_id);
        clean_title = title.strip();
        clean_url = url.strip();
        if t is None or clean_title == "" or clean_url == "" {
            return False;
        }
        t.resources = t.resources + [Resource(title=clean_title, url=clean_url)];
        return True;
    }

    def tagged(tag: str) -> list[TopicSummary] {
        g = self.repo.tag_named(tag.strip().lower());
        if g is None {
            return [];
        }
        return to_summary_dtos([g <-:Tagged:<-][?:Topic]);
    }
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    return TopicService().add_topic(name, summary, hours, tags);
}

def:protect list_topics -> list[TopicSummary] {
    return TopicService().list_topics();
}

def:protect get_topic(topic_id: str) -> TopicView | None {
    return TopicService().get_topic(topic_id);
}

def:protect remove_topic(topic_id: str) -> bool {
    return TopicService().remove_topic(topic_id);
}

def:protect set_learned(topic_id: str, learned: bool) -> bool {
    return TopicService().set_learned(topic_id, learned);
}

def:protect add_resource(topic_id: str, title: str, url: str) -> bool {
    return TopicService().add_resource(topic_id, title, url);
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    return TopicService().tagged(tag);
}
