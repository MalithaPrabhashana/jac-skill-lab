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
