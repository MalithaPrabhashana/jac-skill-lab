import time;
import from store { Person, find_person, connections_of }

node Post {
    has text: str;
    has ts: float = 0.0;
}

edge Wrote: Person --> Post {}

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
    post = Post(text=txt, ts=time.time());
    p +>:Wrote:+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = find_person(person_id);
    if p is None {
        return [];
    }
    entries: list[tuple[float, str, str]] = [];
    for other in connections_of(p) {
        for post in [other ->:Wrote:->] {
            entries.append((post.ts, other.name, post.text));
        }
    }
    entries_sorted = sorted(entries, key=lambda (e: tuple[float, str, str]) -> float { return -e[0]; });
    return [PostView(author=e[1], text=e[2]) for e in entries_sorted];
}
