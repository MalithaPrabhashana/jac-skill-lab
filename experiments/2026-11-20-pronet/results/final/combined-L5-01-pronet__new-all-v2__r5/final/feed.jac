import from store { Person, _find_person, _knows_neighbors }

node Post {
    has text: str;
    has seq: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

obj _FeedItem {
    has seq: int;
    has view: PostView;
}

def _all_posts() -> list[Post] {
    posts: list[Post] = [];
    for p in [root -->][?:Person] {
        posts.extend([p ->:Wrote:->]);
    }
    return posts;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = _find_person(person_id);
    t = text.strip();
    if p is None or not t {
        return False;
    }
    seq = len(_all_posts());
    p +>:Wrote:+> Post(text=t, seq=seq);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    items: list[_FeedItem] = [];
    for n in _knows_neighbors(p) {
        for post in [n ->:Wrote:->] {
            items.append(_FeedItem(seq=post.seq, view=PostView(author=n.name, text=post.text)));
        }
    }
    items = sorted(items, key=lambda (it: _FeedItem) -> int { return -it.seq; });
    return [it.view for it in items];
}
