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
    names = set();
    for n in [r ->:Door:locked == False:->] {
        names.add(n.name);
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names = set();
    for n in [r <-:Door:<-] {
        if n != r {
            names.add(n.name);
        }
    }
    return sorted(names);
}

walker LootWalker {
    has keys: list[str] = [];
    has seen: list[Room] = [];
    has total: int = 0;

    can step with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        self.total += here.gold;
        next_rooms: list[Room] = [here ->:Door:locked == False:->];
        for k in self.keys {
            next_rooms += [here ->:Door:locked == True, key == k:->];
        }
        visit next_rooms;
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    start spawn w;
    return w.total;
}

def unlock(r: Room, key: str) -> int {
    target_key = key;
    doors = [edge r ->:Door:locked == True, key == target_key:->];
    n = len(doors);
    for d in doors {
        d.locked = False;
    }
    return n;
}

def brick_up(r: Room) -> int {
    doors: list[Door] = [];
    for d in [edge r ->:Door:->] {
        if d not in doors {
            doors.append(d);
        }
    }
    for d in [edge r <-:Door:<-] {
        if d not in doors {
            doors.append(d);
        }
    }
    n = len(doors);
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return n;
}

with entry:__main__ {
    a = Room(name="Entrance", gold=0);
    b = Room(name="Hall", gold=5);
    c = Room(name="Vault", gold=50);
    d = Room(name="Trap", gold=2);

    door(a, b);
    door(b, c, locked=True, key="gold-key");
    door(c, a, locked=True, key="skeleton-key");
    door(b, d);
    door(d, d);

    print(open_exits(a));
    print(open_exits(b));
    print(entrances(b));
    print(entrances(a));

    print(loot(a, []));
    print(loot(a, ["gold-key"]));

    print(unlock(b, "gold-key"));
    print(loot(a, []));

    print(brick_up(d));
}
