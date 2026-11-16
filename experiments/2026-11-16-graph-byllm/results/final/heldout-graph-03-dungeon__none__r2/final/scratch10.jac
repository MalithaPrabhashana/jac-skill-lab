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
    out_edges = [edge r ->:Door:->];
    in_edges = [edge r <-:Door:<-];
    count = len(out_edges) + len(in_edges);
    for ed in out_edges {
        if ed in in_edges {
            count -= 1;
        }
    }
    for ed in out_edges {
        del ed;
    }
    for ed in in_edges {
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
    print("r1 out", [edge r1 ->:Door:->]);
    print("r1 in", [edge r1 <-:Door:<-]);
    print("r2 out", [edge r2 ->:Door:->]);
}
