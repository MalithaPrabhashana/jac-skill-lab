node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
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

with entry:__main__ {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    d = Page(title="D");

    a +>:Link(anchor="to b", nofollow=False):+> b;
    b +>:Link(anchor="to c", nofollow=False):+> c;
    c +>:Link(anchor="back to a", nofollow=False):+> a;
    b +>:Link(anchor="to d nofollow", nofollow=True):+> d;

    result = a spawn Crawler();
    print("titles:", sorted(result.titles));
}
