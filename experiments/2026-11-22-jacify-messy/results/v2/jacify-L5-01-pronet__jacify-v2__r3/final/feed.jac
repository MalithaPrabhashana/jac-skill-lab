"""Posts and the feed: what a person's connections have written, newest first."""

import from store { Post, find_person, person_neighbours, create_post, posts_by_authors_newest_first, post_author }

obj PostView {
    has author: str;
    has text: str;
}

def:protect add_post(person_id: str, text: str) -> bool {
    person = find_person(person_id);
    clean = text.strip();
    if person is None or not clean {
        return False;
    }
    create_post(person, clean);
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    friend_ids = [jid(p) for p in person_neighbours(person)];
    posts = posts_by_authors_newest_first(friend_ids);
    out: list[PostView] = [];
    for p in posts {
        author = post_author(p);
        name = author.name if author is not None else "";
        out.append(PostView(author=name, text=p.text));
    }
    return out;
}
