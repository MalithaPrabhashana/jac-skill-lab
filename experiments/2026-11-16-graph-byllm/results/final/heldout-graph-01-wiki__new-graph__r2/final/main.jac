node Page { has title: str; }
edge Link: Page --> Page { has anchor: str; has nofollow: bool = False; }

walker Crawl {
    has seen: list[Page] = [];
    can step with Page entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Link:nofollow == False:->];
    }
}

def link(a: Page, b: Page, anchor: str, nofollow: bool = False) -> None {
    a +>:Link(anchor=anchor, nofollow=nofollow):+> b;
}

def backlinks(p: Page) -> list[str] {
    titles: set[str] = set();
    for src in [p <-:Link:<-] {
        titles.add(src.title);
    }
    return sorted(titles);
}

def anchors_to(a: Page, b: Page) -> list[str] {
    anchors: list[str] = [];
    for e in [edge a ->:Link:-> b] {
        anchors.append(e.anchor);
    }
    return sorted(anchors);
}

def crawl(start: Page) -> list[str] {
    w = Crawl();
    start spawn w;
    titles = [pg.title for pg in w.seen if pg != start];
    return sorted(titles);
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        linkers = [src for src in [p <-:Link:<-] if src != p];
        if len(linkers) == 0 {
            result.append(p.title);
        }
    }
    return sorted(result);
}

def unlink(a: Page, b: Page) -> int {
    n = len([edge a ->:Link:-> b]);
    del [edge a ->:Link:-> b];
    return n;
}

with entry:__main__ {
    home = Page(title="Home");
    about = Page(title="About");
    contact = Page(title="Contact");
    orphan_page = Page(title="Orphan");

    link(home, about, "about us");
    link(home, contact, "contact us", nofollow=True);
    link(about, home, "back home");
    link(about, contact, "reach us");
    link(about, contact, "or email us");
    link(home, home, "self link");

    print(backlinks(home));
    print(anchors_to(about, contact));
    print(crawl(home));
    print(orphans([home, about, contact, orphan_page]));
    print(unlink(about, contact));
    print(anchors_to(about, contact));
}
