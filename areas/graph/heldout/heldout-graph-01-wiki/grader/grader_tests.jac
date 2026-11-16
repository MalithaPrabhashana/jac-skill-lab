import from main { Page, link, backlinks, anchors_to, crawl, orphans, unlink }

test "backlinks are sources, sorted, each once" {
    t = Page(title="t"); z = Page(title="z"); a = Page(title="a"); o = Page(title="o");
    link(z, t, "one"); link(a, t, "two"); link(a, t, "three", nofollow=True); link(t, o, "out");
    assert backlinks(t) == ["a", "z"];
    assert backlinks(o) == ["t"];
    assert backlinks(z) == [];
}

test "anchors between two pages only" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c");
    link(a, b, "see b"); link(a, b, "also b", nofollow=True); link(a, c, "see c"); link(b, a, "back");
    assert anchors_to(a, b) == ["also b", "see b"];
    assert anchors_to(b, a) == ["back"];
    assert anchors_to(c, a) == [];
}

test "crawl follows chains" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c"); d = Page(title="d");
    link(a, b, "x"); link(b, c, "x"); link(c, d, "x");
    assert crawl(a) == ["b", "c", "d"];
    assert crawl(d) == [];
}

test "crawl skips nofollow links" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c"); d = Page(title="d");
    link(a, b, "x"); link(a, c, "ad", nofollow=True); link(c, d, "x");
    assert crawl(a) == ["b"];
}

test "crawl reaches a page through a followed link even if another is nofollow" {
    a = Page(title="a"); b = Page(title="b");
    link(a, b, "spam", nofollow=True); link(a, b, "real");
    assert crawl(a) == ["b"];
}

test "crawl survives circles and never lists start" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c");
    link(a, b, "x"); link(b, c, "x"); link(c, a, "x"); link(b, a, "x"); link(c, c, "self");
    assert crawl(a) == ["b", "c"];
}

test "orphans ignore self links" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c"); d = Page(title="d");
    link(a, b, "x", nofollow=True); link(c, c, "me"); link(d, a, "x");
    assert orphans([a, b, c, d]) == ["c", "d"];
}

test "unlink removes only a to b" {
    a = Page(title="a"); b = Page(title="b"); c = Page(title="c");
    link(a, b, "1"); link(a, b, "2", nofollow=True); link(b, a, "back"); link(a, c, "keep");
    assert unlink(a, b) == 2;
    assert anchors_to(a, b) == [];
    assert anchors_to(b, a) == ["back"];
    assert anchors_to(a, c) == ["keep"];
    assert backlinks(a) == ["b"];
    assert unlink(a, b) == 0;
}
