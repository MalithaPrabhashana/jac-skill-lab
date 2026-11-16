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
    srcs = [p <-:Link:<-];
    titles: list[str] = [];
    for s in srcs {
        if s.title not in titles {
            titles.append(s.title);
        }
    }
    return sorted(titles);
}

def anchors_to(a: Page, b: Page) -> list[str] {
    edges = [edge a ->:Link:->];
    result: list[str] = [];
    for e in edges {
        if e.__jac__.target.archetype == b {
            result.append(e.anchor);
        }
    }
    return sorted(result);
}

walker Crawler {
    has seen: list[Page] = [];
    can step with Page entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Link:nofollow == False:->];
    }
}

def crawl(start: Page) -> list[str] {
    w = Crawler();
    start spawn w;
    titles: list[str] = [];
    for p in w.seen {
        if p == start {
            continue;
        }
        if p.title not in titles {
            titles.append(p.title);
        }
    }
    return sorted(titles);
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        srcs = [p <-:Link:<-];
        has_incoming = False;
        for s in srcs {
            if s != p {
                has_incoming = True;
            }
        }
        if not has_incoming {
            result.append(p.title);
        }
    }
    return sorted(result);
}

def unlink(a: Page, b: Page) -> int {
    edges = [edge a ->:Link:->];
    to_delete: list[Link] = [];
    for e in edges {
        if e.__jac__.target.archetype == b {
            to_delete.append(e);
        }
    }
    count = len(to_delete);
    del to_delete;
    return count;
}

with entry:__main__ {
    home = Page(title="Home");
    about = Page(title="About");
    contact = Page(title="Contact");

    link(home, about, "learn more");
    link(home, contact, "reach us");
    link(about, home, "back home", nofollow=True);
    link(about, contact, "say hi");

    print(backlinks(home));
    print(anchors_to(home, contact));
    print(crawl(home));
    print(orphans([home, about, contact]));
    print(unlink(home, contact));
}
