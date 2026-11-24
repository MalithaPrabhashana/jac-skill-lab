import from store { Person, Post, Wrote, find_person, knows_neighbors }

glob post_seq: int = 0;

obj PostView {
    has author: str;
    has text: str;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    txt = text.strip();
    if p is None or not txt {
        return False;
    }
    post_seq += 1;
    p +>:Wrote:+> Post(text=txt, seq=post_seq);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    views: list[PostView] = [];
    seqs: list[int] = [];
    for n in knows_neighbors(p) {
        for post in [n ->:Wrote:->] {
            views.append(PostView(author=n.name, text=post.text));
            seqs.append(post.seq);
        }
    }
    order = sorted(range(len(views)), key=lambda (i: int) -> int { return -seqs[i]; });
    return [views[i] for i in order];
}
