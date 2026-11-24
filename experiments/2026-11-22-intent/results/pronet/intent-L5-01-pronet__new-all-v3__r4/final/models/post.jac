import time;
import from .person { Person, find_person }
import from .edges { get_connections }

node Post {
    has text: str,
        ts: float = 0.0;
}

edge Authored: Person --> Post {}

obj FeedItem {
    has post: Post,
        author_id: str,
        author_name: str;
}

def:protect add_post(person_id: str, text: str) -> Post | None {
    p = find_person(person_id);
    if p is None or not text.strip() {
        return None;
    }
    return p +>:Authored():+> Post(text=text.strip(), ts=time.time());
}

def get_posts(person: Person) -> list[Post] {
    return [person ->:Authored:->];
}

def:protect list_posts(person_id: str) -> list[Post] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    return sorted(get_posts(p), key=lambda (post: Post) -> float { return -post.ts; });
}

def:protect get_feed(person_id: str) -> list[FeedItem] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    items: list[FeedItem] = [];
    for c in get_connections(p) {
        for post in get_posts(c) {
            items.append(FeedItem(post=post, author_id=jid(c), author_name=c.name));
        }
    }
    return sorted(items, key=lambda (item: FeedItem) -> float { return -item.post.ts; });
}
