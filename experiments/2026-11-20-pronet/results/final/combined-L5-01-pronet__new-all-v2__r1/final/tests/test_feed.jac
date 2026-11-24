import from store { PersonSummary, add_person, connect }
import from feed { add_post, feed }

def unwrap_summary(p: PersonSummary | None) -> PersonSummary {
    assert p is not None;
    return p;
}

test "feed shows connections posts newest first, not own" {
    a = unwrap_summary(add_person("Ida", "", []));
    b = unwrap_summary(add_person("Jan", "", []));
    connect(a.id, b.id);
    ok1 = add_post(b.id, "  first  ");
    assert ok1;
    ok2 = add_post(b.id, "second");
    assert ok2;
    ok_self = add_post(a.id, "self post");
    assert ok_self;
    bad = add_post(a.id, "   ");
    assert not bad;
    posts = feed(a.id);
    assert len(posts) == 2;
    assert posts[0].text == "second";
    assert posts[1].text == "first";
    assert posts[0].author == "Jan";
}

test "feed empty for unknown person" {
    assert feed("nope") == [];
}
