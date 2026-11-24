"""Posts written by people, and a person's feed of their connections' posts."""

import from store { Person, find_person, conns }

node Post {
    has text: str,
        seq: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str = "",
        text: str = "";
}

def all_posts -> list[Post] {
    out: list[Post] = [];
    for p in [root -->][?:Person] {
        out.extend([p ->:Wrote:->][?:Post]);
    }
    return out;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    clean = text.strip();
    if p is None or clean == "" {
        return False;
    }
    top = 0;
    for x in all_posts() {
        top = max(top, x.seq);
    }
    p +>:Wrote:+> Post(text=clean, seq=top + 1);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    found: list[Post] = [];
    author: dict[str, str] = {};
    for f in conns(p) {
        for post in [f ->:Wrote:->][?:Post] {
            found.append(post);
            author[jid(post)] = f.name;
        }
    }
    return [PostView(author=author[jid(x)], text=x.text) for x in sorted(found, key=seq_key, reverse=True)];
}

def seq_key(x: Post) -> int {
    return x.seq;
}
