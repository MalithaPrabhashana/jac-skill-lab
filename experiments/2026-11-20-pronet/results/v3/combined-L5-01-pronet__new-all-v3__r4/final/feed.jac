import from store { Person, Knows }

node Post {
    has text: str,
        seq: int;
}

node _Seq {
    has n: int = 0;
}

edge Wrote: Person --> Post {}

obj PostView {
    has author: str,
        text: str;
}

obj _Entry {
    has seq: int,
        author: str,
        text: str;
}

def _find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id { return p; }
    }
    return None;
}

def _next_seq() -> int {
    seqs = [root -->][?:_Seq];
    s: _Seq | None = None;
    if len(seqs) > 0 { s = seqs[0]; } else { s = root ++> _Seq(n=0); }
    s.n += 1;
    return s.n;
}

def:protect add_post(person_id: str, text: str) -> bool {
    p = _find_person(person_id);
    t = text.strip();
    if p is None or t == "" { return False; }
    p +>:Wrote():+> Post(text=t, seq=_next_seq());
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    p = _find_person(person_id);
    if p is None { return []; }
    neighbors = [p ->:Knows:->] + [p <-:Knows:<-];
    entries: list[_Entry] = [];
    for n in neighbors {
        for post in [n ->:Wrote:->] {
            entries.append(_Entry(seq=post.seq, author=n.name, text=post.text));
        }
    }
    entries_sorted = sorted(entries, key=lambda (e: _Entry) -> int { return -e.seq; });
    return [PostView(author=e.author, text=e.text) for e in entries_sorted];
}
