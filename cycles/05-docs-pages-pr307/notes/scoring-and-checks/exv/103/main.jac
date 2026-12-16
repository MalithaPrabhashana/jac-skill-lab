node Dir {
    has name: str;
}

walker Wide {
    has order: list[str] = [];

    can at_dir with Dir entry {
        self.order.append(here.name);
        visit [-->];
    }
}

walker Deep {
    has order: list[str] = [];

    can at_dir with Dir entry {
        self.order.append(here.name);
        visit :0: [-->];
    }
}

with entry {
    a = Dir(name="a");
    b = a ++> Dir(name="b");
    c = a ++> Dir(name="c");
    b ++> Dir(name="b1");
    b ++> Dir(name="b2");
    c ++> Dir(name="c1");
    print((a spawn Wide()).order);
    print((a spawn Deep()).order);
}
