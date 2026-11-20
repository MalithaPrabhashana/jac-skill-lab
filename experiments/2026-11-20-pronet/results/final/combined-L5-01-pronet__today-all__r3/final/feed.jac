import time;
import from store { Person, Knows }

node Post {
    has text: str;
    has created_at: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str;
    has text: str;
}

def _find_person(person_id: str) -> Person | None {
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:protect add_post(person_id: str, text: str) -> bool {
    clean_text = text.strip();
    if clean_text == "" {
        return False;
    }
    p = _find_person(person_id);
    if p is None {
        return False;
    }
    p +>:Wrote():+> Post(text=clean_text, created_at=time.time_ns());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = _find_person(person_id);
    if p is None {
        return [];
    }
    connections = [p ->:Knows:->] + [p <-:Knows:<-];
    rows: list[tuple[int, str, str]] = [];
    for c in connections {
        for post in [c ->:Wrote:->] {
            rows.append((-post.created_at, c.name, post.text));
        }
    }
    rows.sort();
    return [PostView(author=r[1], text=r[2]) for r in rows];
}
