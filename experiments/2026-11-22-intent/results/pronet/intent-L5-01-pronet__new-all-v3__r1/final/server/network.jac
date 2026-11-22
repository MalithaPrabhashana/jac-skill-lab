"""Shared social graph: one public network reachable by every logged-in user."""

import time;

node NetworkRoot {}

node Person {
    has name: str;
    has headline: str = "";
    has company: str = "";
    has skills: list[str] = [];
}

node Post {
    has text: str;
    has ts: float;
}

node JobOpening {
    has title: str;
    has company: str;
    has description: str = "";
    has skills: list[str] = [];
}

edge Connection: Person --> Person {}
edge Authored: Person --> Post {}

glob _anchor_cache: str = "";
glob ANCHOR_FILE: str = "network_anchor.txt";

def:priv make_fresh_anchor() -> str {
    made = root ++> NetworkRoot();
    grant(made, level=AccessLevel.CONNECT);
    new_id = jid(made);
    f = open(ANCHOR_FILE, "w");
    f.write(new_id);
    f.close();
    return new_id;
}

def:priv anchor_id() -> str {
    if _anchor_cache != "" {
        return _anchor_cache;
    }
    content: str = "";
    try {
        f = open(ANCHOR_FILE, "r");
        content = f.read().strip();
        f.close();
    } except Exception {
        content = "";
    }
    if content != "" and jobj(content) is not None {
        _anchor_cache = content;
        return content;
    }
    new_id = make_fresh_anchor();
    _anchor_cache = new_id;
    return new_id;
}

def:priv anchor_node() -> object {
    return jobj(anchor_id());
}

def:priv publish(n: object) -> None {
    grant(n, level=AccessLevel.CONNECT);
}

def:pub list_people() -> list[Person] {
    anc = anchor_node();
    return [anc -->][?:Person];
}

def:priv find_person(id: str) -> Person | None {
    for p in list_people() {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

def:pub get_person(id: str) -> Person | None {
    return find_person(id);
}

def:protect my_person() -> Person | None {
    mine = [root -->][?:Person];
    if len(mine) > 0 {
        return mine[0];
    }
    return None;
}

def:protect ensure_my_person(name: str, headline: str, company: str, skills: list[str]) -> Person {
    existing = my_person();
    if existing is not None {
        return existing;
    }
    made = root ++> Person(name=name, headline=headline, company=company, skills=skills);
    publish(made);
    anc = anchor_node();
    anc ++> made;
    return made;
}

def:protect update_my_person(headline: str, company: str, skills: list[str]) -> bool {
    p = my_person();
    if p is None {
        return False;
    }
    p.headline = headline;
    p.company = company;
    p.skills = skills;
    return True;
}

def:protect connect_people(other_id: str) -> bool {
    me = my_person();
    other = find_person(other_id);
    if me is None or other is None or jid(me) == jid(other) {
        return False;
    }
    if other in [me ->:Connection:->] {
        return False;
    }
    me +>:Connection():+> other;
    other +>:Connection():+> me;
    return True;
}

def:pub connections_of(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    return [p ->:Connection:->];
}

def:pub suggestions_for(person_id: str) -> list[Person] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    mine = [p ->:Connection:->];
    mine_ids: list[str] = [jid(m) for m in mine];
    mine_ids.append(jid(p));
    counts: dict[str, int] = {};
    candidates: dict[str, Person] = {};
    for friend in mine {
        for fof in [friend ->:Connection:->] {
            fid = jid(fof);
            if fid in mine_ids {
                continue;
            }
            counts[fid] = counts.get(fid, 0) + 1;
            candidates[fid] = fof;
        }
    }
    ranked = sorted(candidates.keys(), key=lambda (k: str) { -counts[k]; });
    return [candidates[k] for k in ranked];
}

def:pub feed_for(person_id: str) -> list[Post] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    posts: list[Post] = [];
    for friend in [p ->:Connection:->] {
        posts.extend([friend ->:Authored:->]);
    }
    return sorted(posts, key=lambda (post: Post) { -post.ts; });
}

def:protect create_post(text: str) -> Post | None {
    me = my_person();
    if me is None or text.strip() == "" {
        return None;
    }
    made = me +>:Authored():+> Post(text=text.strip(), ts=time.time());
    publish(made);
    return made;
}

def:pub posts_of(person_id: str) -> list[Post] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    return sorted([p ->:Authored:->], key=lambda (post: Post) { -post.ts; });
}

def:pub list_jobs() -> list[JobOpening] {
    anc = anchor_node();
    return [anc -->][?:JobOpening];
}

def:priv find_job(id: str) -> JobOpening | None {
    for j in list_jobs() {
        if jid(j) == id {
            return j;
        }
    }
    return None;
}

def:pub get_job(id: str) -> JobOpening | None {
    return find_job(id);
}

def:protect create_job(title: str, company: str, description: str, skills: list[str]) -> JobOpening | None {
    if title.strip() == "" {
        return None;
    }
    made = root ++> JobOpening(title=title.strip(), company=company.strip(), description=description.strip(), skills=skills);
    publish(made);
    anc = anchor_node();
    anc ++> made;
    return made;
}
