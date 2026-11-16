node Page { has title: str; }
edge Link: Page --> Page { has anchor: str; has nofollow: bool = False; }

with entry:__main__ {
    a = Page(title="A");
    b = Page(title="B");
    a +>:Link(anchor="x"):+> b;
    a +>:Link(anchor="y"):+> b;
    c = Page(title="C");
    a +>:Link(anchor="z"):+> c;
    n = len([edge a ->:Link:-> b]);
    del [edge a ->:Link:-> b];
    print(n);
    print(len([a ->:Link:-> b]));
    print(len([a ->:Link:-> c]));
}
