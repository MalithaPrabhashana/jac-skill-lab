node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door:locked=locked, key=key:+> b;
}

def get_edges(r: Room) -> list[Door] {
    return [edge r ->:Door:->];
}

with entry {
    r1 = Room(name="A");
    r2 = Room(name="B");
    door(r1, r2, locked=True, key="k");
    es = get_edges(r1);
    print(es);
}
