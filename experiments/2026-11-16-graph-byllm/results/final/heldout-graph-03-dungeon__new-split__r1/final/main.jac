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
    for n in [r ->:Door:locked == False:->] {
        if n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names: list[str] = [];
    for n in [r <-:Door:<-] {
        if n != r and n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

walker Loot {
    has keys: list[str] = [];
    has total: int = 0;
    has seen: list[Room] = [];

    can step with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        self.total += here.gold;
        next_rooms: list[Room] = [here ->:Door:locked == False:->];
        for k in self.keys {
            next_rooms.extend([here ->:Door:locked == True, key == k:->]);
        }
        visit next_rooms;
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = Loot(keys=keys);
    start spawn w;
    return w.total;
}

def unlock(r: Room, key: str) -> int {
    k: str = key;
    doors = [edge r ->:Door:locked == True, key == k:->];
    n = len(doors);
    for d in doors {
        d.locked = False;
    }
    return n;
}

def brick_up(r: Room) -> int {
    out_edges = [edge r ->:Door:->];
    in_edges = [edge r <-:Door:<-];
    self_loops = 0;
    for n in [r ->:Door:->] {
        if n == r {
            self_loops += 1;
        }
    }
    total = len(out_edges) + len(in_edges) - self_loops;
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return total;
}

with entry:__main__ {
    a = Room(name="Entrance", gold=0);
    b = Room(name="Hall", gold=10);
    c = Room(name="Vault", gold=50);
    d = Room(name="Pit", gold=5);

    door(a, b);
    door(b, c, locked=True, key="gold-key");
    door(b, d);
    door(d, b);
    door(c, c);

    print("open exits of Hall:", open_exits(b));
    print("entrances of Hall:", entrances(b));
    print("loot without key:", loot(a, []));
    print("loot with key:", loot(a, ["gold-key"]));
    print("unlocked:", unlock(b, "gold-key"));
    print("loot after unlock:", loot(a, []));
    print("bricked up:", brick_up(c));
}
