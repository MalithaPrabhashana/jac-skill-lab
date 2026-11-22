"""Posts and the feed of a person's connections, for the logged-in user."""

import from store { Person, find_person, neighbours }

node Post {
    has text: str;
    has seq: int;
}

edge Authored: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

def next_seq -> int {
    best = 0;
    for p in [root -->][?:Person] {
        for post in [p ->:Authored:->] {
            if post.seq > best {
                best = post.seq;
            }
        }
    }
    return best + 1;
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    person +>:Authored:+> Post(text=clean, seq=next_seq());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    friends = neighbours(person);
    posts: list[tuple[int, str, str]] = [];
    for friend in friends {
        for post in [friend ->:Authored:->] {
            posts.append((post.seq, friend.name, post.text));
        }
    }
    ordered = sorted(posts, key=lambda (t: tuple[int, str, str]) -> int { return -t[0]; });
    return [PostView(author=t[1], text=t[2]) for t in ordered];
}
