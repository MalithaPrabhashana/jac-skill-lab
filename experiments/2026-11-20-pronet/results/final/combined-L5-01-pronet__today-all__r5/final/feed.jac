"""Pronet - posts and the feed."""

import from store { Person, find_person, connections_of }

node Post {
    has text: str;
    has seq: int;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

glob _post_seq: int = 0;

def:protect add_post(person_id: str, text: str) -> bool {
    p = find_person(person_id);
    clean_text = text.strip();
    if p is None or clean_text == "" {
        return False;
    }
    _post_seq += 1;
    p +>:Wrote():+> Post(text=clean_text, seq=_post_seq);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    entries: list[tuple[int, str, str]] = [];
    for c in connections_of(p) {
        for post in [c ->:Wrote:->] {
            entries.append((post.seq, c.name, post.text));
        }
    }
    entries.sort(key=lambda (e: tuple[int, str, str]) { -e[0]; });
    return [PostView(author=e[1], text=e[2]) for e in entries];
}
