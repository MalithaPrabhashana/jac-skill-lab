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

def brick_up(r: Room) -> int {
    seen = [];
    for ed in [edge r ->:Door:->] {
        if ed not in seen {
            seen.append(ed);
        }
    }
    for ed in [edge r <-:Door:<-] {
        if ed not in seen {
            seen.append(ed);
        }
    }
    count = len(seen);
    for ed in seen {
        del ed;
    }
    return count;
}

with entry {
    r1 = Room(name="A");
    r2 = Room(name="B");
    door(r1, r1);
    door(r1, r2);
    door(r2, r1);
    print(brick_up(r1));
    print([edge r1 ->:Door:->]);
    print([edge r2 ->:Door:->]);
}
