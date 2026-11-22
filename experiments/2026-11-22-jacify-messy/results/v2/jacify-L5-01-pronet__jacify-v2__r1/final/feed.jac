"""Posts and the feed: the latest posts from a person's connections."""

import from store { Person, Post, Connected, Authored, find_person }

obj PostView {
    has author: str;
    has text: str;
}

def next_seq -> int {
    total = 0;
    for p in [root -->][?:Person] {
        total += len([p ->:Authored:->]);
    }
    return total + 1;
}

def author_name(post: Post) -> str {
    authors = [post <-:Authored:<-];
    return authors[0].name if authors else "";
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
    friends = [person ->:Connected:->] + [person <-:Connected:<-];
    posts: list[Post] = [];
    for f in friends {
        posts.extend([f ->:Authored:->]);
    }
    ordered = sorted(posts, key=lambda (p: Post) -> int { return -p.seq; });
    return [PostView(author=author_name(p), text=p.text) for p in ordered];
}
