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
    r1 = Room(name="A");
    r2 = Room(name="B");
    door(r1, r1);
    door(r1, r2);
    door(r2, r1);
    out1 = [edge r1 ->:Door:->];
    print("out before", len(out1));
    for ed in out1 {
        del ed;
    }
    print("out after delete-out", [edge r1 ->:Door:->]);
    print("in after delete-out", [edge r1 <-:Door:<-]);
    print("r2 out", [edge r2 ->:Door:->]);
}
