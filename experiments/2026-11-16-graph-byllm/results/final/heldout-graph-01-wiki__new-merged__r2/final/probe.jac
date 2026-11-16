node Page { has title: str; }
edge Link: Page --> Page { has anchor: str; has nofollow: bool = False; }

with entry:__main__ {
    a = Page(title="A");
    b = Page(title="B");
    c = Page(title="C");
    a +>:Link(anchor="x"):+> b;
    a +>:Link(anchor="y"):+> c;
    a +>:Link(anchor="z"):+> b;

    edges = [edge a ->:Link:->];
    to_delete: list[Link] = [];
    for e in edges {
        if e.__jac__.target.archetype == b {
            to_delete.append(e);
        }
    }
    print("count", len(to_delete));
    del to_delete;
    remaining = [edge a ->:Link:->];
    print("remaining", len(remaining));
    for e in remaining {
        print(e.anchor);
    }
}
