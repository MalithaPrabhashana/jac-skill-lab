import from store { Person, Post, Wrote, find_person, connected_people }

obj PostView {
    has author: str,
        text: str;
}

def:protect add_post(person_id: str, text: str) -> bool {
    text_t = text.strip();
    if text_t == "" {
        return False;
    }
    person = find_person(person_id);
    if person is None {
        return False;
    }
    post = root ++> Post(text=text_t);
    person +>:Wrote:+> post;
    return True;
}

def:protect feed(person_id: str) -> list[PostView] {
    person = find_person(person_id);
    if person is None {
        return [];
    }
    direct_ids: set[str] = set([jid(n) for n in connected_people(person)]);
    all_posts = [root -->][?:Post];
    result: list[PostView] = [];
    for post in reversed(all_posts) {
        authors = [post <-:Wrote:<-];
        if authors and jid(authors[0]) in direct_ids {
            result.append(PostView(author=authors[0].name, text=post.text));
        }
    }
    return result;
}
