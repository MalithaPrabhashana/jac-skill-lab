import from store { Person, Knows }
import time;

node Post {
    has text: str,
        ts: float;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str,
        text: str;
}

def find_person_feed(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p: Person | None = find_person_feed(person_id);
    clean_text: str = text.strip();
    if p is None or not clean_text {
        return False;
    }
    p +>:Wrote:+> Post(text=clean_text, ts=time.time());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p: Person | None = find_person_feed(person_id);
    if p is None {
        return [];
    }
    out: list[Person] = [p ->:Knows:->];
    inn: list[Person] = [p <-:Knows:<-];
    conns: list[Person] = out + inn;
    dated: list[tuple[float, PostView]] = [];
    for c in conns {
        for post in [c ->:Wrote:->] {
            dated.append((post.ts, PostView(author=c.name, text=post.text)));
        }
    }
    dated_sorted: list[tuple[float, PostView]] = sorted(dated, key=lambda (d: tuple[float, PostView]) -> float { return -d[0]; });
    return [d[1] for d in dated_sorted];
}
