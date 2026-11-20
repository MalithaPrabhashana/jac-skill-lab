import from store { Person, Knows }

node Post {
    has text: str;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str,
        text: str;
}

def _find(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def _connections(p: Person) -> list[Person] {
    out = [p ->:Knows:->];
    inn = [p <-:Knows:<-];
    result: list[Person] = [];
    for o in out {
        result.append(o);
    }
    for i in inn {
        result.append(i);
    }
    return result;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = _find(person_id);
    t = text.strip();
    if p is None or not t {
        return False;
    }
    post = root ++> Post(text=t);
    p +>:Wrote():+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = _find(person_id);
    if p is None {
        return [];
    }
    friends = _connections(p);
    friend_ids = [jid(f) for f in friends];
    all_posts = [root -->][?:Post];
    result: list[PostView] = [];
    for post in all_posts[::-1] {
        authors = [post <-:Wrote:<-];
        if not authors {
            continue;
        }
        author = authors[0];
        if jid(author) in friend_ids {
            result.append(PostView(author=author.name, text=post.text));
        }
    }
    return result;
}
