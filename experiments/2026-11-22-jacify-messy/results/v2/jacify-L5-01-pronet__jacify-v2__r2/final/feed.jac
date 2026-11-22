"""Posts written by people, shown in their connections' feeds."""

import from store { Person, Post, Wrote, neighbours, find_person }

obj PostView {
    has author: str,
        text: str;
}

glob post_seq: int = 0;

def author_of(post: Post) -> str {
    authors = [post <-:Wrote:<-];
    return authors[0].name if authors else "";
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    post_seq += 1;
    post = root ++> Post(text=clean, seq=post_seq);
    person +>:Wrote:+> post;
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
        posts.extend([f ->:Wrote:->]);
    }
    posts_sorted = sorted(posts, key=lambda (p: Post) -> int { return -p.seq; });
    return [PostView(author=author_of(p), text=p.text) for p in posts_sorted];
}
