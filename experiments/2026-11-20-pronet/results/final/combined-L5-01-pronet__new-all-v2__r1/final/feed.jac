import from store { Person, Knows }

node Post {
    has text: str,
        seq: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str,
        text: str;
}

def find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def connections_of(p: Person) -> list[Person] {
    result: list[Person] = [];
    for q in [p ->:Knows:->] {
        if q not in result {
            result.append(q);
        }
    }
    for q in [p <-:Knows:<-] {
        if q not in result {
            result.append(q);
        }
    }
    return result;
}

def next_seq() -> int {
    max_seq = 0;
    for p in [root -->][?:Person] {
        for post in [p ->:Wrote:->] {
            if post.seq > max_seq {
                max_seq = post.seq;
            }
        }
    }
    return max_seq + 1;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    if p is None {
        return False;
    }
    clean_text = text.strip();
    if not clean_text {
        return False;
    }
    p +>:Wrote():+> Post(text=clean_text, seq=next_seq());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    entries: list[tuple[int, str, str]] = [];
    for c in connections_of(p) {
        for post in [c ->:Wrote:->] {
            entries.append((post.seq, c.name, post.text));
        }
    }
    ordered = sorted(entries, key=lambda (e: tuple[int, str, str]) -> int { return -e[0]; });
    return [PostView(author=e[1], text=e[2]) for e in ordered];
}
