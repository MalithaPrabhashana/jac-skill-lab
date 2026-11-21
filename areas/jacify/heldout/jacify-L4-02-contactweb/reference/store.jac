"""People on the user's root, joined by Knows edges. A connection has no direction."""

node Person {
    has name: str,
        about: str;
}

edge Knows: Person --> Person {}

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        about: str = "",
        connections: list[PersonSummary] = [];
}

obj Suggestion {
    has name: str = "",
        shared: int = 0;
}

"""Breadth-first walk from the start, remembering how each person was first reached."""
walker Route {
    has goal: str = "",
        dist: dict[str, int] = {},
        prev: dict[str, str] = {};

    can step with Person entry {
        here_id = jid(here);
        if here_id == self.goal {
            return;
        }
        d = self.dist[here_id];
        for p in friends(here) {
            known = self.dist.get(jid(p), -1);
            if known == -1 or known > d + 1 {
                self.dist[jid(p)] = d + 1;
                self.prev[jid(p)] = here_id;
                visit p;
            }
        }
    }
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def find_by_name(name: str) -> Person | None {
    want = name.strip().lower();
    for p in [root -->][?:Person] {
        if p.name.lower() == want {
            return p;
        }
    }
    return None;
}

def friends(p: Person) -> list[Person] {
    return [p ->:Knows:->] + [p <-:Knows:<-];
}

def name_key(p: Person) -> str {
    return p.name.lower();
}

def summaries(people: list[Person]) -> list[PersonSummary] {
    return [PersonSummary(id=jid(p), name=p.name) for p in sorted(people, key=name_key)];
}

def friend_names(p: Person) -> list[str] {
    return [f.name for f in sorted(friends(p), key=name_key)];
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" or find_by_name(clean) is not None {
        return None;
    }
    made = root ++> Person(name=clean, about=about.strip());
    return PersonSummary(id=jid(made), name=clean);
}

def:protect list_people -> list[PersonSummary] {
    return summaries([root -->][?:Person]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    p = find_person(person_id);
    if p is None {
        return None;
    }
    return PersonView(id=person_id, name=p.name, about=p.about, connections=summaries(friends(p)));
}

def:protect remove_person(person_id: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    del p;
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or a_id == b_id or b in friends(a) {
        return False;
    }
    a +>:Knows:+> b;
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = find_person(a_id);
    b = find_person(b_id);
    if a is None or b is None or b not in friends(a) {
        return False;
    }
    del [edge a ->:Knows:-> b];
    del [edge b ->:Knows:-> a];
    return True;
}

def suggestion_key(s: Suggestion) -> tuple[int, str] {
    return (-s.shared, s.name.lower());
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    direct = friends(p);
    counts: dict[str, int] = {};
    names: dict[str, str] = {};
    for f in direct {
        for other in friends(f) {
            if other != p and other not in direct {
                counts[jid(other)] = counts.get(jid(other), 0) + 1;
                names[jid(other)] = other.name;
            }
        }
    }
    found = [Suggestion(name=names[i], shared=c) for (i, c) in counts.items()];
    return sorted(found, key=suggestion_key);
}

def:protect intro_path(from_id: str, to_id: str) -> list[str] {
    start = find_person(from_id);
    goal = find_person(to_id);
    if start is None or goal is None {
        return [];
    }
    w = Route(goal=to_id, dist={from_id: 0}, prev={});
    start spawn w;
    if to_id != from_id and to_id not in w.prev {
        return [];
    }
    chain: list[str] = [to_id];
    while chain[-1] != from_id {
        chain.append(w.prev[chain[-1]]);
    }
    chain.reverse();
    people = [find_person(i) for i in chain];
    return [p.name for p in people if p is not None];
}
