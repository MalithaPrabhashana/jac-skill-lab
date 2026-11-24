import from store { Person, Knows }

node Post {
    has text: str;
    has seq: int;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

def _find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _next_seq -> int {
    best = -1;
    for p in [root -->][?:Person] {
        for post in [p ->:Wrote:->] {
            if post.seq > best {
                best = post.seq;
            }
        }
    }
    return best + 1;
}

def:protect add_post(person_id: str, text: str) -> bool {
    clean_text = text.strip();
    p = _find_person(person_id);
    if p is None or not clean_text {
        return False;
    }
    p +>:Wrote():+> Post(text=clean_text, seq=_next_seq());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    connections = [p ->:Knows:->] + [p <-:Knows:<-];
    posts: list[Post] = [];
    authors: dict[int, str] = {};
    for c in connections {
        for post in [c ->:Wrote:->] {
            posts.append(post);
            authors[post.seq] = c.name;
        }
    }
    posts = sorted(posts, key=lambda (post: Post) { return -post.seq; });
    return [PostView(author=authors[post.seq], text=post.text) for post in posts];
}
