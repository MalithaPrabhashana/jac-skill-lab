node Page {
    has title: str;
}

edge Link: Page --> Page {
    has anchor: str;
    has nofollow: bool = False;
}

with entry {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    a +>:Link:anchor="x", nofollow=False:+> b;
    c +>:Link:anchor="y", nofollow=True:+> b;
    print("preds of b:", [b <-:Link:<-]);
    print("succs of a:", [a ->:Link:->]);
    es = [edge a ->:Link:-> b];
    cnt = len(es);
    del es;
    print("count:", cnt);
    print("after del:", [a ->:Link:->]);
}
