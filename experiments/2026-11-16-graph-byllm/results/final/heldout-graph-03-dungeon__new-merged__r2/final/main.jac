node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door(locked=locked, key=key):+> b;
}

def open_exits(r: Room) -> list[str] {
    out_nodes = [r ->:Door:locked==False:->];
    names: list[str] = [];
    for n in out_nodes {
        if n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    in_nodes = [r <-:Door:<-];
    names: list[str] = [];
    for n in in_nodes {
        if n != r and n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

walker LootWalker {
    has keys: list[str] = [];
    has seen: list[Room] = [];

    can step with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Door:locked==False:->];
        for k in self.keys {
            visit [here ->:Door:locked==True, key==k:->];
        }
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    start spawn w;
    total = 0;
    for rm in w.seen {
        total += rm.gold;
    }
    return total;
}

def unlock(r: Room, key: str) -> int {
    k: str = key;
    edges = [edge r ->:Door:locked==True, key==k:->];
    for e in edges {
        e.locked = False;
    }
    return len(edges);
}

def brick_up(r: Room) -> int {
    out_edges = [edge r ->:Door:->];
    in_edges = [edge r <-:Door:<-];
    out_nodes = [r ->:Door:->];
    self_loops: int = 0;
    for n in out_nodes {
        if n == r {
            self_loops += 1;
        }
    }
    count = len(out_edges) + len(in_edges) - self_loops;
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return count;
}

with entry:__main__ {
    a = Room(name="Entry", gold=0);
    b = Room(name="Hall", gold=5);
    c = Room(name="Vault", gold=50);
    d = Room(name="Trap", gold=0);

    door(a, b);
    door(b, c, locked=True, key="gold key");
    door(c, a);
    door(b, d, locked=True, key="iron key");
    door(d, d);

    print(open_exits(a));
    print(open_exits(b));
    print(entrances(c));
    print(loot(a, []));
    print(loot(a, ["gold key"]));
    print(unlock(b, "gold key"));
    print(open_exits(b));
    print(brick_up(d));
}
