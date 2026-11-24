import from store { Person, person_by_id, connected_people }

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

glob post_seq: int = 0;

def:protect add_post(person_id: str, text: str) -> bool {
    trimmed = text.strip();
    person = person_by_id(person_id);
    if person is None or trimmed == "" {
        return False;
    }
    post_seq += 1;
    post = Post(text=trimmed, seq=post_seq);
    person +>:Wrote:+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = person_by_id(person_id);
    if person is None {
        return [];
    }
    items: list[_FeedItem] = [];
    for c in connected_people(person) {
        for p in [c ->:Wrote:->] {
            items.append(_FeedItem(seq=p.seq, view=PostView(author=c.name, text=p.text)));
        }
    }
    items_sorted = sorted(items, key=lambda (it: _FeedItem) { -it.seq; });
    return [it.view for it in items_sorted];
}
