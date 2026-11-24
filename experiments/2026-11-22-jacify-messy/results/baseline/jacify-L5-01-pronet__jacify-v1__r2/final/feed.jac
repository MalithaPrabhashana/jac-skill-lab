"""Posts and the feed: what a person's connections have written."""

import from store { Person, find_person, person_neighbours }

node Post { has text: str; has seq: int; }
node Counters { has next_post: int = 0; }

edge Authored: Person --> Post {}

obj PostView { has author: str; has text: str; }
obj PostEntry { has seq: int; has author: str; has text: str; }

def post_counter -> Counters {
    existing = [root --> ][?:Counters];
    if existing {
        return existing[0];
    }
    return root ++> Counters();
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    counter = post_counter();
    counter.next_post += 1;
    person +>:Authored:+> Post(text=clean, seq=counter.next_post);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    entries: list[PostEntry] = [];
    for friend in person_neighbours(person) {
        for post in [friend ->:Authored:->] {
            entries.append(PostEntry(seq=post.seq, author=friend.name, text=post.text));
        }
    }
    ranked = sorted(entries, key=lambda (e: PostEntry) -> int { return -e.seq; });
    return [PostView(author=e.author, text=e.text) for e in ranked];
}
