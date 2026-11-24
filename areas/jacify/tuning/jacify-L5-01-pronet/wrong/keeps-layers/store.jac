"""People on the graph, behind the original's repository, service and DTO-mapper layers."""

node Person {
    has name: str,
        headline: str,
        skills: list[str];
}

edge Knows: Person --> Person {}

node Company {
    has name: str;
}

edge WorksAt: Person --> Company {
    has title: str;
}

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "",
        connections: list[PersonSummary] = [];
}

def name_key(p: Person) -> str {
    return p.name.lower();
}

# Repositories: the only code that walks the graph.
obj PersonRepository {
    def all -> list[Person] {
        return [root -->][?:Person];
    }

    def find(person_id: str) -> Person | None {
        for p in self.all() {
            if jid(p) == person_id {
                return p;
            }
        }
        return None;
    }

    def by_name(name: str) -> Person | None {
        for p in self.all() {
            if p.name.lower() == name.lower() {
                return p;
            }
        }
        return None;
    }

    def create(name: str, headline: str, skills: list[str]) -> Person {
        return root ++> Person(name=name, headline=headline, skills=skills);
    }

    def neighbours(p: Person) -> list[Person] {
        return [p ->:Knows:->] + [p <-:Knows:<-];
    }

    def company_of(p: Person) -> Company | None {
        cs = [p ->:WorksAt:->][?:Company];
        return cs[0] if cs else None;
    }

    def title_of(p: Person, c: Company) -> str {
        return [edge p ->:WorksAt:-> c][0].title;
    }
}

obj CompanyRepository {
    def get_or_create(name: str) -> Company {
        for c in [root -->][?:Company] {
            if c.name.lower() == name.lower() {
                return c;
            }
        }
        return root ++> Company(name=name);
    }
}

# Mappers between nodes and DTOs.
def to_summary_dto(p: Person) -> PersonSummary {
    return PersonSummary(id=jid(p), name=p.name);
}

def to_summary_dtos(people: list[Person]) -> list[PersonSummary] {
    return [to_summary_dto(p) for p in sorted(people, key=name_key)];
}

def to_view_dto(p: Person, connections: list[Person], company: str, title: str) -> PersonView {
    return PersonView(
        id=jid(p), name=p.name, headline=p.headline, skills=list(p.skills), company=company,
        title=title, connections=to_summary_dtos(connections)
    );
}

def clean_skills(skills: list[str]) -> list[str] {
    out: list[str] = [];
    for s in skills {
        k = s.strip().lower();
        if k != "" and k not in out {
            out.append(k);
        }
    }
    return out;
}

# Services: the business rules, on top of the repositories.
obj PersonService {
    def add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
        repo = PersonRepository();
        clean = name.strip();
        if clean == "" or repo.by_name(clean) is not None {
            return None;
        }
        return to_summary_dto(repo.create(clean, headline.strip(), clean_skills(skills)));
    }

    def list_people -> list[PersonSummary] {
        return to_summary_dtos(PersonRepository().all());
    }

    def get_person(person_id: str) -> PersonView | None {
        repo = PersonRepository();
        p = repo.find(person_id);
        if p is None {
            return None;
        }
        c = repo.company_of(p);
        if c is None {
            return to_view_dto(p, repo.neighbours(p), "", "");
        }
        return to_view_dto(p, repo.neighbours(p), c.name, repo.title_of(p, c));
    }

    def remove_person(person_id: str) -> bool {
        p = PersonRepository().find(person_id);
        if p is None {
            return False;
        }
        for x in [p -->] {
            if not isinstance(x, Person) and not isinstance(x, Company) {
                del x;
            }
        }
        del p;
        return True;
    }

    def connect(a_id: str, b_id: str) -> bool {
        repo = PersonRepository();
        a = repo.find(a_id);
        b = repo.find(b_id);
        if a is None or b is None or a_id == b_id or b in repo.neighbours(a) {
            return False;
        }
        a +>:Knows:+> b;
        return True;
    }

    def disconnect(a_id: str, b_id: str) -> bool {
        repo = PersonRepository();
        a = repo.find(a_id);
        b = repo.find(b_id);
        if a is None or b is None {
            return False;
        }
        if b in [a ->:Knows:->] {
            del [edge a ->:Knows:-> b];
            return True;
        }
        if a in [b ->:Knows:->] {
            del [edge b ->:Knows:-> a];
            return True;
        }
        return False;
    }

    def set_job(person_id: str, company: str, title: str) -> bool {
        repo = PersonRepository();
        p = repo.find(person_id);
        cname = company.strip();
        if p is None or cname == "" {
            return False;
        }
        target = CompanyRepository().get_or_create(cname);
        old = repo.company_of(p);
        if old is not None {
            del [edge p ->:WorksAt:-> old];
        }
        p +>:WorksAt(title=title.strip()):+> target;
        return True;
    }
}

obj NetworkService {
    def colleagues(person_id: str) -> list[str] {
        repo = PersonRepository();
        p = repo.find(person_id);
        if p is None {
            return [];
        }
        c = repo.company_of(p);
        if c is None {
            return [];
        }
        others = [x for x in [c <-:WorksAt:<-][?:Person] if jid(x) != person_id];
        return [x.name for x in sorted(others, key=name_key)];
    }

    def suggestions(person_id: str) -> list[str] {
        repo = PersonRepository();
        p = repo.find(person_id);
        if p is None {
            return [];
        }
        mine = repo.neighbours(p);
        mutual: dict[str, int] = {};
        names: dict[str, str] = {};
        for f in mine {
            for g in repo.neighbours(f) {
                gid = jid(g);
                if gid == person_id or g in mine {
                    continue;
                }
                mutual[gid] = mutual.get(gid, 0) + 1;
                names[gid] = g.name;
            }
        }
        ranked = sorted([(-mutual[k], names[k].lower(), names[k]) for k in mutual.keys()]);
        return [r[2] for r in ranked];
    }

    def degree(a_id: str, b_id: str) -> int {
        repo = PersonRepository();
        a = repo.find(a_id);
        b = repo.find(b_id);
        if a is None or b is None {
            return -1;
        }
        dist: dict[str, int] = {a_id: 0};
        frontier: list[Person] = [a];
        while frontier {
            nxt: list[Person] = [];
            for p in frontier {
                if jid(p) == b_id {
                    return dist[b_id];
                }
                for q in repo.neighbours(p) {
                    if jid(q) not in dist {
                        dist[jid(q)] = dist[jid(p)] + 1;
                        nxt.append(q);
                    }
                }
            }
            frontier = nxt;
        }
        return -1;
    }
}

# Used by feed.jac and ai.jac.
def find_person(person_id: str) -> Person | None {
    return PersonRepository().find(person_id);
}

def conns(p: Person) -> list[Person] {
    return PersonRepository().neighbours(p);
}

# Endpoints: thin controllers over the services.
def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    return PersonService().add_person(name, headline, skills);
}

def:protect list_people -> list[PersonSummary] {
    return PersonService().list_people();
}

def:protect get_person(person_id: str) -> PersonView | None {
    return PersonService().get_person(person_id);
}

def:protect remove_person(person_id: str) -> bool {
    return PersonService().remove_person(person_id);
}

def:protect connect(a_id: str, b_id: str) -> bool {
    return PersonService().connect(a_id, b_id);
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    return PersonService().disconnect(a_id, b_id);
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    return PersonService().set_job(person_id, company, title);
}

def:protect colleagues(person_id: str) -> list[str] {
    return NetworkService().colleagues(person_id);
}

def:protect suggestions(person_id: str) -> list[str] {
    return NetworkService().suggestions(person_id);
}

def:protect degree(a_id: str, b_id: str) -> int {
    return NetworkService().degree(a_id, b_id);
}
