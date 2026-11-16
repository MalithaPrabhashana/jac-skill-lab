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
    titles: set[str] = {n.title for n in [p <-:Link:<-]};
    return sorted(titles);
}

def anchors_to(a: Page, b: Page) -> list[str] {
    return sorted([e.anchor for e in [edge a ->:Link:-> b]]);
}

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

def crawl(start: Page) -> list[str] {
    w = Crawl();
    start spawn w;
    return sorted([pg.title for pg in w.seen if pg != start]);
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        others = [n for n in [p <-:Link:<-] if n != p];
        if len(others) == 0 {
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

    link(home, about, "about us");
    link(home, contact, "contact us");
    link(about, home, "back home");
    link(about, contact, "reach out", nofollow=True);

    print(backlinks(about));
    print(anchors_to(about, contact));
    print(crawl(home));
    print(orphans([home, about, contact]));
    print(unlink(about, contact));
}
