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
    names: list[str] = [];
    for rm in [r ->:Door:locked == False:->] {
        if rm.name not in names {
            names.append(rm.name);
        }
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names: list[str] = [];
    for rm in [r <-:Door:<-] {
        if rm == r {
            continue;
        }
        if rm.name not in names {
            names.append(rm.name);
        }
    }
    return sorted(names);
}

walker LootWalker {
    has keys: list[str] = [];
    has visited: list[Room] = [];

    can step with Room entry {
        if here in self.visited {
            skip;
        }
        self.visited.append(here);
        reachable: list[Room] = [here ->:Door:locked == False:->];
        for k in self.keys {
            reachable.extend([here ->:Door:locked == True, key == k:->]);
        }
        visit reachable;
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    start spawn w;
    total = 0;
    for rm in w.visited {
        total += rm.gold;
    }
    return total;
}

def unlock(r: Room, key: str) -> int {
    target_key = key;
    doors = [edge r ->:Door:locked == True, key == target_key:->];
    for d in doors {
        d.locked = False;
    }
    return len(doors);
}

def brick_up(r: Room) -> int {
    out_edges = [edge r ->:Door:->];
    in_edges = [edge r <-:Door:<-];
    all_edges = [];
    for e in out_edges {
        if e not in all_edges {
            all_edges.append(e);
        }
    }
    for e in in_edges {
        if e not in all_edges {
            all_edges.append(e);
        }
    }
    count = len(all_edges);
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return count;
}

with entry:__main__ {
    a = Room(name="Hall", gold=5);
    b = Room(name="Vault", gold=50);
    c = Room(name="Pit", gold=0);

    door(a, b, locked=True, key="brass");
    door(a, c);
    door(c, a);

    print(open_exits(a));
    print(entrances(a));
    print(loot(a, []));
    print(loot(a, ["brass"]));
    print(unlock(a, "brass"));
    print(brick_up(c));
}
