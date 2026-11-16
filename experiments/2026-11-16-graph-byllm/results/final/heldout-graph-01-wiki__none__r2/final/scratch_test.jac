import main;

with entry {
    a = main.Page(title="A");
    b = main.Page(title="B");
    c = main.Page(title="C");
    d = main.Page(title="D");

    main.link(a, b, "to-b");
    main.link(a, b, "also-to-b", False);
    main.link(b, c, "to-c");
    main.link(c, a, "back-to-a");
    main.link(b, d, "nofollow-to-d", True);
    main.link(a, a, "self-loop");

    print("backlinks(a)", main.backlinks(a));
    print("backlinks(b)", main.backlinks(b));
    print("backlinks(d)", main.backlinks(d));

    print("anchors_to(a,b)", main.anchors_to(a, b));
    print("anchors_to(b,a)", main.anchors_to(b, a));
    print("anchors_to(a,d)", main.anchors_to(a, d));

    print("crawl(a)", main.crawl(a));
    print("crawl(d)", main.crawl(d));

    print("orphans([a,b,c,d])", main.orphans([a, b, c, d]));

    removed = main.unlink(a, b);
    print("unlink(a,b) removed", removed);
    print("anchors_to(a,b) after", main.anchors_to(a, b));
    print("anchors_to(b,c) after (unaffected)", main.anchors_to(b, c));
    print("backlinks(b) after", main.backlinks(b));
}
