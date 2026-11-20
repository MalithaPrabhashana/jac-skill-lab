"""Pronet - posts and the feed."""

import from store { Person, Knows }

node Post {
    has text: str = "";
    has seq: int = 0;
}

edge Wrote: Person --> Post {}

node Counter {
    has value: int = 0;
}

obj PostView {
    has author: str;
    has text: str;
}

def find_person(person_id: str) -> Person | None {
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def connections_of(p: Person) -> list[Person] {
    result: list[Person] = [];
    seen: set[str] = set();
    for o in [p ->:Knows:->] {
        if jid(o) not in seen {
            seen.add(jid(o));
            result.append(o);
        }
    }
    for i in [p <-:Knows:<-] {
        if jid(i) not in seen {
            seen.add(jid(i));
            result.append(i);
        }
    }
    return result;
}

def next_seq -> int {
    counters = [root --> ][?:Counter];
    c = None;
    if len(counters) == 0 {
        c = root ++> Counter(value=0);
    } else {
        c = counters[0];
    }
    c.value += 1;
    return c.value;
}

def:protect add_post(person_id: str, text: str) -> bool {
    trimmed = text.strip();
    if trimmed == "" {
        return False;
    }
    p = find_person(person_id);
    if p is None {
        return False;
    }
    post = Post(text=trimmed, seq=next_seq());
    p +>:Wrote():+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    items: list[tuple[int, str, str]] = [];
    for c in connections_of(p) {
        for post in [c ->:Wrote:->] {
            items.append((post.seq, c.name, post.text));
        }
    }
    items.sort(key=lambda (t: tuple[int, str, str]) { -t[0]; });
    return [PostView(author=t[1], text=t[2]) for t in items];
}
