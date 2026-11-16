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
    titles = [n.title for n in [p <-:Link:<-]];
    return sorted(set(titles));
}

def anchors_to(a: Page, b: Page) -> list[str] {
    edges = [edge a ->:Link:-> b];
    return sorted([e.anchor for e in edges]);
}

walker Crawler {
    has titles: list[str] = [];
    has seen: list[str] = [];
    has visited_any: bool = False;

    can traverse with Page entry {
        id = jid(here);
        if id in self.seen {
            skip;
        }
        self.seen.append(id);
        if self.visited_any {
            self.titles.append(here.title);
        }
        self.visited_any = True;
        visit [here ->:Link:nofollow == False:->];
    }
}

def crawl(start: Page) -> list[str] {
    result = start spawn Crawler();
    return sorted(result.titles);
}

def orphans(pages: list[Page]) -> list[str] {
    result: list[str] = [];
    for p in pages {
        incoming = [p <-:Link:<-];
        is_orphan = True;
        for src in incoming {
            if src != p {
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
    edges = [edge a ->:Link:-> b];
    count = len(edges);
    del [edge a ->:Link:-> b];
    return count;
}

with entry:__main__ {
    home = Page(title="Home");
    about = Page(title="About");
    contact = Page(title="Contact");

    link(home, about, "about us");
    link(home, contact, "contact us");
    link(about, home, "back home");

    print("backlinks(home):", backlinks(home));
    print("anchors_to(home, about):", anchors_to(home, about));
    print("crawl(home):", crawl(home));
    print("orphans:", orphans([home, about, contact]));
    print("unlink(home, about):", unlink(home, about));
    print("anchors_to(home, about) after unlink:", anchors_to(home, about));

    lonely = Page(title="Lonely");
    link(lonely, lonely, "self");
    print("orphans with self-link:", orphans([home, about, contact, lonely]));

    nf = Page(title="NoFollowTarget");
    link(home, nf, "see also", True);
    print("backlinks(nf) with nofollow:", backlinks(nf));
    print("crawl(home) does not include nf via nofollow-only path:", crawl(home));

    link(home, contact, "contact again");
    print("anchors_to(home, contact) multiple:", anchors_to(home, contact));

    print("unlink with no links returns 0:", unlink(contact, nf));
}
