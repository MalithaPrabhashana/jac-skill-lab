node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

def link(a: Page, b: Page, anchor: str, nofollow: bool = False) -> None {
    a +>:Link:anchor=anchor, nofollow=nofollow:+> b;
}

def backlinks(p: Page) -> list[str] {
    titles: set[str] = set();
    for n in [p <-:Link:<-] {
        titles.add(n.title);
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

walker Crawler {
    has visited: list[Page] = [];
    has result: set[str] = set();

    can go with Page entry {
        for n in [here ->:Link:nofollow == False:->] {
            if n not in self.visited {
                self.visited.append(n);
                self.result.add(n.title);
                visit n;
            }
        }
    }
}

def crawl(start: Page) -> list[str] {
    w = Crawler();
    w.visited.append(start);
    start spawn w;
    return sorted(w.result);
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        others: list[Page] = [];
        for n in [p <-:Link:<-] {
            if n != p {
                others.append(n);
            }
        }
        if len(others) == 0 {
            result.append(p.title);
        }
    }
    return sorted(result);
}

def unlink(a: Page, b: Page) -> int {
    es = [edge a ->:Link:-> b];
    cnt = len(es);
    del es;
    return cnt;
}

with entry {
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
    print("unlink(Home, Contact):", unlink(home, contact));
    print("crawl(Home) after unlink:", crawl(home));
}
