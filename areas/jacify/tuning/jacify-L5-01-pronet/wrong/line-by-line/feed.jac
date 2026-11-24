"""Posts and the feed, as SQL on the store's connection."""

import from store { q, row, neighbour_ids }

obj PostView {
    has author: str = "",
        text: str = "";
}

def:protect add_post(person_id: str, text: str) -> bool {
    r = row(person_id);
    clean = text.strip();
    if r is None or clean == "" {
        return False;
    }
    q("INSERT INTO posts (author_id, text) VALUES (?, ?)", (r[0], clean));
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    r = row(person_id);
    if r is None {
        return [];
    }
    ids = neighbour_ids(r[0]);
    if len(ids) == 0 {
        return [];
    }
    marks = ",".join(["?" for _ in ids]);
    rows = q(
        f"SELECT p.name, x.text FROM posts x JOIN people p ON p.id = x.author_id WHERE x.author_id IN ({marks}) ORDER BY x.id DESC",
        tuple(ids)
    );
    return [PostView(author=x[0], text=x[1]) for x in rows];
}
