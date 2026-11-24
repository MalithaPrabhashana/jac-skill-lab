import from store { Person, find_person, neighbors }

node Post {
    has text: str;
    has seq: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

obj FeedItem {
    has seq: int;
    has view: PostView;
}

def next_seq -> int {
    people = [root -->][?:Person];
    maxseq = 0;
    for p in people {
        for post in [p ->:Wrote:->] {
            if post.seq > maxseq {
                maxseq = post.seq;
            }
        }
    }
    return maxseq + 1;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    t = text.strip();
    if p is None or t == "" {
        return False;
    }
    post = Post(text=t, seq=next_seq());
    p +>:Wrote:+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    items: list[FeedItem] = [];
    for n in neighbors(p) {
        for post in [n ->:Wrote:->] {
            items.append(FeedItem(seq=post.seq, view=PostView(author=n.name, text=post.text)));
        }
    }
    items.sort(key=lambda (it: FeedItem) { -it.seq; });
    return [it.view for it in items];
}
