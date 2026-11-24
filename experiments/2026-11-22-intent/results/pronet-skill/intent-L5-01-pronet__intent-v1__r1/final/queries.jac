import from store { Person, Post, Connects, Authored, find_person }

obj Suggestion {
    has person_id: str,
        name: str,
        headline: str,
        mutual: int;
}

def:protect connections(person_id: str) -> list[Person] {
    person = find_person(person_id);
    if person is None { return []; }
    return [person ->:Connects:->];
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    person = find_person(person_id);
    if person is None { return []; }
    direct: list[Person] = [person ->:Connects:->];
    direct_ids: list[str] = [jid(p) for p in direct];

    counts: dict[str, int] = {};
    pmap: dict[str, Person] = {};
    for friend in direct {
        for fof in [friend ->:Connects:->] {
            fof_id = jid(fof);
            if fof_id == person_id or fof_id in direct_ids { continue; }
            counts[fof_id] = counts.get(fof_id, 0) + 1;
            pmap[fof_id] = fof;
        }
    }

    items: list[Suggestion] = [
        Suggestion(person_id=pid, name=pmap[pid].name, headline=pmap[pid].headline, mutual=cnt)
        for (pid, cnt) in counts.items()
    ];
    return sorted(items, key=lambda (s: Suggestion) -> int { return -s.mutual; });
}

def:protect feed(person_id: str) -> list[Post] {
    person = find_person(person_id);
    if person is None { return []; }
    posts: list[Post] = [];
    for friend in [person ->:Connects:->] {
        posts.extend([friend ->:Authored:->]);
    }
    return sorted(posts, key=lambda (p: Post) -> int { return -p.ts; });
}
