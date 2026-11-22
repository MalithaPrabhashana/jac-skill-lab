"""Posts and the feed: what a person's connections have written."""

import from store { Person, Post, Authored, find_person, neighbours, next_post_seq }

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
    post = Post(text=clean, seq=next_post_seq());
    person +>:Authored():+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    posts: list[Post] = [];
    authors: dict[str, str] = {};
    for friend in neighbours(person) {
        for post in [friend ->:Authored:->][?:Post] {
            posts.append(post);
            authors[jid(post)] = friend.name;
        }
    }
    ordered = sorted(posts, key=lambda (p: Post) -> int { return -p.seq; });
    return [PostView(author=authors[jid(p)], text=p.text) for p in ordered];
}
