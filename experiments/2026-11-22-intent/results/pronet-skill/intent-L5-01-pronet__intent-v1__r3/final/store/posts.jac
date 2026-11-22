import from .people { Person, get_person, ConnectedTo }
import time;

node Post {
    has content: str;
    has created_at: float;
}

edge Authored: Person --> Post {}

def:protect add_post(person_id: str, content: str) -> Post | None {
    if not content.strip() {
        return None;
    }
    p = get_person(person_id);
    if p is None {
        return None;
    }
    post = Post(content=content.strip(), created_at=time.time());
    p +>:Authored:+> post;
    return post;
}

obj FeedItem {
    has post: Post;
    has author: Person;
}

def:protect feed_for(person_id: str) -> list[FeedItem] {
    p = get_person(person_id);
    if p is None {
        return [];
    }
    friends: list[Person] = [p ->:ConnectedTo:->];
    items: list[FeedItem] = [];
    for f in friends {
        for post in [f ->:Authored:->] {
            items.append(FeedItem(post=post, author=f));
        }
    }
    return sorted(items, key=lambda (it: FeedItem) -> float { return -it.post.created_at; });
}
