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
    sources = [p <-:Link:<-];
    titles = list(set([s.title for s in sources]));
    return sorted(titles);
}

def anchors_to(a: Page, b: Page) -> list[str] {
    edges = [edge a ->:Link:-> b];
    return sorted([e.anchor for e in edges]);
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
    titles = [p.title for p in w.seen if p != start];
    return sorted(list(set(titles)));
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        sources = [p <-:Link:<-];
        is_orphan = True;
        for s in sources {
            if s != p {
                is_orphan = False;
                break;
            }
        }
        if is_orphan {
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
    link(home, about, "learn more");
    link(about, home, "back home");
    print(crawl(home));
    print(backlinks(about));
    print(anchors_to(home, about));
    print(unlink(home, about));
}
