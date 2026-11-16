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

with entry {
    r1 = Room(name="A", gold=5);
    r2 = Room(name="B", gold=10);
    door(r1, r2);
    print(r1.name, r2.name);
}
