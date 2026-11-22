"""Posts written by people, shown in their connections' feeds."""

import from store { Person, find_person, neighbours }

node Post {
    has text: str;
    has seq: int;
}

edge Authored: Person --> Post {}

glob next_post_seq: int = 0;

obj PostView {
    has author: str;
    has text: str;
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    next_post_seq = next_post_seq + 1;
    person +>:Authored:+> Post(text=clean, seq=next_post_seq);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    items: list[tuple[int, str, str]] = [];
    for friend in neighbours(person) {
        for post in [friend ->:Authored:->] {
            items.append((post.seq, friend.name, post.text));
        }
    }
    items = sorted(items, key=lambda (t: tuple[int, str, str]) -> int { return -t[0]; });
    return [PostView(author=t[1], text=t[2]) for t in items];
}
