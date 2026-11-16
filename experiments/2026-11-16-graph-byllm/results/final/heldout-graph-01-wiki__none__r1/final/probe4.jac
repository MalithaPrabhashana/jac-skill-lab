import from main {Page, link, backlinks, anchors_to, crawl, orphans, unlink}

with entry {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    link(a, b, "one");
    link(a, b, "two");
    link(b, a, "back");
    link(a, c, "self-ish");
    link(c, c, "self");

    print("anchors a->b:", anchors_to(a, b));
    print("unlink a->b:", unlink(a, b));
    print("anchors a->b after:", anchors_to(a, b));
    print("anchors b->a still:", anchors_to(b, a));
    print("anchors a->c still:", anchors_to(a, c));
    print("backlinks(b):", backlinks(b));
    print("orphans [a,b,c]:", orphans([a, b, c]));
}
