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
    a +>:Link:anchor="hi", nofollow=False:+> b;
    a +>:Link:anchor="there", nofollow=True:+> b;
    print("nodes:", [a ->:Link:-> b]);
    print("edges:", [edge a ->:Link:-> b]);
    print("filtered nodes:", [a ->:Link:nofollow==False:-> b]);
    print("incoming nodes:", [b <-:Link:<- a]);
    print("incoming edges:", [edge b <-:Link:<- a]);
    print("del test");
    es = [edge a ->:Link:-> b];
    del es;
    print("after del nodes:", [a ->:Link:-> b]);
}
