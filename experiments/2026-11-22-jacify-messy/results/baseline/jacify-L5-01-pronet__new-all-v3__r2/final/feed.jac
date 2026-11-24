"""Posts and the feed: what the logged-in user's connections have written."""

import from store { Person, find_person, neighbours }

node Post {
    has text: str,
        seq: int;
}

node Counter {
    has value: int = 0;
}

edge Authored: Person --> Post {}

obj PostView {
    has author: str,
        text: str;
}

def get_counter -> Counter {
    existing = [root -->][?:Counter];
    if existing {
        return existing[0];
    }
    return root ++> Counter();
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    clean = text.strip();
    if p is None or not clean {
        return False;
    }
    c = get_counter();
    c.value += 1;
    p +>:Authored():+> Post(text=clean, seq=c.value);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    pairs: list[tuple[Post, Person]] = [];
    for f in neighbours(p) {
        for post in [f ->:Authored:->] {
            pairs.append((post, f));
        }
    }
    ranked = sorted(pairs, key=lambda (t: tuple[Post, Person]) -> int { return -t[0].seq; });
    return [PostView(author=f.name, text=post.text) for (post, f) in ranked];
}
