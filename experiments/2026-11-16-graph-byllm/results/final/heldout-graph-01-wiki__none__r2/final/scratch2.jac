node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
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

with entry {
    p1 = Page(title="A");
    p2 = Page(title="B");
    p3 = Page(title="C");
    p1 +>:Link(anchor="x"):+> p2;
    p2 +>:Link(anchor="y"):+> p3;
    p3 +>:Link(anchor="z"):+> p1;
    p4 = Page(title="D");
    p2 +>:Link(anchor="nf", nofollow=True):+> p4;

    c = Crawler();
    result = p1 spawn c;
    print("visited", c.visited);
    print("result type", result);
}
