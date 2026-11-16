node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

walker Crawler {
    has visited: list[str] = [];

    can start with Page entry {
        print(here.title);
    }
}

with entry {
    p1 = Page(title="A");
    p2 = Page(title="B");
    p3 = Page(title="C");
    p1 +>:Link(anchor="x", nofollow=False):+> p2;
    p1 +>:Link(anchor="y", nofollow=True):+> p2;
    p2 +>:Link(anchor="z"):+> p3;
    root ++> p1;

    outs = [p1 -->];
    print("outs", [n.title for n in outs]);

    outs2 = [p1 ->:Link:->];
    print("outs2", [n.title for n in outs2]);

    outs3 = [p1 ->:Link:nofollow == False:->];
    print("outs3", [n.title for n in outs3]);

    ins = [p2 <--];
    print("ins", [n.title for n in ins]);

    edges_out = [edge p1 -->];
    print("edges_out", [e.anchor for e in edges_out]);
    print("num outs (raw)", len([p1 -->]));

    to_p2 = [edge p1 --> p2];
    print("to_p2", [e.anchor for e in to_p2]);

    del_count = 0;
    for e in [edge p1 --> p2] {
        del e;
        del_count += 1;
    }
    print("del_count", del_count);
    print("after delete outs", [n.title for n in [p1 -->]]);

    p1 spawn Crawler();
}
