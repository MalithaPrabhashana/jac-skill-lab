"""Posts and the feed: what a person's connections have written, newest first."""

import time;

import from store { find_person, neighbours }

node Post {
    has author: str,
        text: str,
        ts: int;
}

obj PostView {
    has author: str,
        text: str;
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    person ++> Post(author=person.name, text=clean, ts=time.time_ns());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    friends = neighbours(person);
    posts: list[Post] = [];
    for f in friends {
        posts.extend([f -->][?:Post]);
    }
    posts = sorted(posts, key=lambda (p: Post) -> int { return -p.ts; });
    return [PostView(author=p.author, text=p.text) for p in posts];
}
