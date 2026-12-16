node Dir {
    has name: str;
}

walker Leaves {
    has found: list[str] = [];

    can at_dir with Dir entry {
        visit [-->] else {
            self.found.append(here.name);
        }
    }
}

with entry {
    a = Dir(name="a");
    b = a ++> Dir(name="b");
    a ++> Dir(name="c");
    b ++> Dir(name="b1");
    print((a spawn Leaves()).found);
}
