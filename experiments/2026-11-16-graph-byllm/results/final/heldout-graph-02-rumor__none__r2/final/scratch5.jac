node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

walker Spreader {
    has min_weight: int;
    has max_hops: int;
    has heard: dict[str, int] = {};

    can begin with Person entry {
        hop = self.heard.get(here.name, 0);
        print("visiting", here.name, "at hop", hop);
        if hop < self.max_hops {
            nxts = [here ->:Trusts:weight >= self.min_weight:-> ];
            for n in nxts {
                if n.name not in self.heard {
                    self.heard[n.name] = hop + 1;
                    visit n;
                }
            }
        }
    }
}

with entry {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    d = Person(name="D");
    a +>:Trusts(weight=5):+> b;
    b +>:Trusts(weight=5):+> c;
    a +>:Trusts(weight=5):+> d;
    c +>:Trusts(weight=5):+> a;

    w = Spreader(min_weight=1, max_hops=2);
    w.heard[a.name] = 0;
    w spawn a;
    print(w.heard);
}
