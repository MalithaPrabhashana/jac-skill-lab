node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

walker Crawler {
    has start_node: Page;
    has visited: list[Page] = [];
    has titles: list[str] = [];

    can on_page with Page entry {
        if here in self.visited {
            skip;
        }
        self.visited.append(here);
        if here != self.start_node {
            self.titles.append(here.title);
        }
        visit [here ->:Link:nofollow == False:->];
    }
}

def link(a: Page, b: Page, anchor: str, nofollow: bool = False) -> None {
    a +>:Link(anchor=anchor, nofollow=nofollow):+> b;
}

def backlinks(p: Page) -> list[str] {
    srcs = [p <-:Link:<-];
    titles = [s.title for s in srcs];
    return sorted(set(titles));
}

def anchors_to(a: Page, b: Page) -> list[str] {
    es = [edge a ->:Link:-> b];
    return sorted([e.anchor for e in es]);
}

def crawl(start: Page) -> list[str] {
    result = start spawn Crawler(start_node=start);
    return sorted(set(result.titles));
}

def orphans(pages: list[Page]) -> list[str] {
    out = [];
    for p in pages {
        srcs = [p <-:Link:<-];
        others = [s for s in srcs if s != p];
        if len(others) == 0 {
            out.append(p.title);
        }
    }
    return sorted(out);
}

def unlink(a: Page, b: Page) -> int {
    count = len([edge a ->:Link:-> b]);
    del [edge a ->:Link:-> b];
    return count;
}

with entry:__main__ {
    home = Page(title="Home");
    about = Page(title="About");
    contact = Page(title="Contact");

    link(home, about, "About us");
    link(home, contact, "Contact us", nofollow=True);
    link(about, home, "Back home");

    print("backlinks(Home):", backlinks(home));
    print("anchors Home->About:", anchors_to(home, about));
    print("crawl(Home):", crawl(home));
    print("orphans:", orphans([home, about, contact]));
    print("unlink(Home, About):", unlink(home, about));
}
