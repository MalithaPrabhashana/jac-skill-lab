node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

walker Crawler {
    has visited: list[Page] = [];
    has result: list[str] = [];

    can go with Page entry {
        for n in [here ->:Link:nofollow == False:->] {
            if n not in self.visited {
                self.visited.append(n);
                self.result.append(n.title);
                visit n;
            }
        }
    }
}

with entry {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    a +>:Link:anchor="x", nofollow=False:+> b;
    b +>:Link:anchor="y", nofollow=False:+> c;
    c +>:Link:anchor="z", nofollow=False:+> a;
    w = Crawler();
    w.visited.append(a);
    a spawn w;
    print(sorted(w.result));
}
