import from store { Person, Knows, Post, Wrote }

obj PostView {
    has author: str,
        text: str;
}

def:priv find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:priv neighbors(p: Person) -> list[Person] {
    result: list[Person] = [];
    for n in [p ->:Knows:->] {
        result.append(n);
    }
    for n in [p <-:Knows:<-] {
        result.append(n);
    }
    return result;
}

def:priv next_ts -> int {
    max_ts = 0;
    for p in [root -->][?:Person] {
        for post in [p ->:Wrote:->] {
            if post.ts > max_ts {
                max_ts = post.ts;
            }
        }
    }
    return max_ts + 1;
}

def:protect add_post(person_id: str, text: str) -> bool {
    clean_text = text.strip();
    p = find_person(person_id);
    if p is None or clean_text == "" {
        return False;
    }
    p +>:Wrote:+> Post(text=clean_text, ts=next_ts());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    posts: list[Post] = [];
    authors: dict[str, str] = {};
    for n in neighbors(p) {
        for post in [n ->:Wrote:->] {
            posts.append(post);
            authors[jid(post)] = n.name;
        }
    }
    sorted_posts = sorted(posts, key=lambda (post: Post) -> int { return -post.ts; });
    return [PostView(author=authors[jid(post)], text=post.text) for post in sorted_posts];
}
