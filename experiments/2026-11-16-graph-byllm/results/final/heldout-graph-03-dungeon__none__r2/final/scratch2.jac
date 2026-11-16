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

def open_exits(r: Room) -> list[str] {
    names = set();
    for n in [r ->:Door:locked==False:->] {
        names.add(n.name);
    }
    return sorted(names);
}

with entry {
    r1 = Room(name="A", gold=5);
    r2 = Room(name="B", gold=10);
    r3 = Room(name="C", gold=1);
    door(r1, r2);
    door(r1, r3, locked=True, key="gold");
    print(open_exits(r1));
}
