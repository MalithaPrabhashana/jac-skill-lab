node Page { has title: str; }
edge Link: Page --> Page { has anchor: str; has nofollow: bool = False; }

with entry:__main__ {
    a = Page(title="A");
    b = Page(title="B");
    a +>:Link(anchor="x"):+> b;
    a +>:Link(anchor="y"):+> b;
    n = len([edge a ->:Link:-> b]);
    del [edge a ->:Link:-> b];
    print(n);
    print(len([edge a ->:Link:-> b]));
    print([t.title for t in [b <-:Link:<-]]);

}
