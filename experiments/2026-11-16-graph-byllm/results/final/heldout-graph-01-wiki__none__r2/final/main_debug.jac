node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

def link(a: Page, b: Page, anchor: str, nofollow: bool = False) -> None {
    a +>:Link(anchor=anchor, nofollow=nofollow):+> b;
}

def backlinks(p: Page) -> list[str] {
    return sorted({src.title for src in [p <--]});
}

def anchors_to(a: Page, b: Page) -> list[str] {
    result: list[str] = [];
    for e in [edge a --> b] {
        result.append(e.anchor);
    }
    return sorted(result);
}

walker Crawler {
    has visited: set[str] = set();

    can start with Page entry {
        self.visited.add(here.title);
        for n in [->:Link:nofollow == False:->] {
            if n.title not in self.visited {
                visit n;
            }
        }
    }
}

def crawl(start: Page) -> list[str] {
    c = Crawler();
    start spawn c;
    result = sorted(c.visited);
    result.remove(start.title);
    return result;
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        linkers = [src for src in [p <--] if src != p];
        if len(linkers) == 0 {
            result.append(p.title);
        }
    }
    return sorted(result);
}

def unlink(a: Page, b: Page) -> int {
    count = 0;
    for e in [edge a --> b] {
        del e;
        count += 1;
    }
    return count;
}

with entry {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    d = Page(title="D");

    link(a, b, "to-b");
    link(a, b, "also-to-b", False);
    link(b, c, "to-c");
    link(c, a, "back-to-a");
    link(b, d, "nofollow-to-d", True);
    link(a, a, "self-loop");

    print("backlinks(a)", backlinks(a));
    print("backlinks(b)", backlinks(b));
    print("backlinks(d)", backlinks(d));

    print("anchors_to(a,b)", anchors_to(a, b));
    print("anchors_to(b,a)", anchors_to(b, a));
    print("anchors_to(a,d)", anchors_to(a, d));

    print("crawl(a)", crawl(a));
    print("crawl(d)", crawl(d));

    e = Page(title="E");
    f = Page(title="F");
    link(f, f, "self-only");
    print("orphans([a,b,c,d,e,f])", orphans([a, b, c, d, e, f]));

    removed = unlink(a, b);
    print("unlink(a,b) removed", removed);
    print("anchors_to(a,b) after", anchors_to(a, b));
    print("anchors_to(b,c) after (unaffected)", anchors_to(b, c));
    print("backlinks(b) after", backlinks(b));
}
