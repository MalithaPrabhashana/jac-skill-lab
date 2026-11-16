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

def unlock(r: Room, key: str) -> int {
    count = 0;
    for ed in [edge r ->:Door:->] {
        if ed.locked and ed.key == key {
            ed.locked = False;
            count += 1;
        }
    }
    return count;
}

def brick_up(r: Room) -> int {
    count = 0;
    for ed in [edge r ->:Door:->] {
        del ed;
        count += 1;
    }
    for ed in [edge r <-:Door:<-] {
        del ed;
        count += 1;
    }
    return count;
}

with entry {
    r1 = Room(name="A");
    r2 = Room(name="B");
    r3 = Room(name="C");
    door(r1, r2, locked=True, key="k");
    door(r3, r1, locked=True, key="k2");
    print(unlock(r1, "k"));
    for ed in [edge r1 ->:Door:->] {
        print(ed.locked);
    }
    print(brick_up(r1));
    print([edge r1 ->:Door:->]);
    print([edge r3 ->:Door:->]);
}
