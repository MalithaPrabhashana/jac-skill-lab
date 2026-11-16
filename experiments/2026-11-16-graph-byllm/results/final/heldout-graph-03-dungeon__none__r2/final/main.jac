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
    names: set[str] = set();
    for n in [r ->:Door:locked == False:->] {
        names.add(n.name);
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names: set[str] = set();
    for n in [r <-:Door:<-] {
        if n.name != r.name {
            names.add(n.name);
        }
    }
    return sorted(names);
}

walker LootWalker {
    has keys: list[str];
    has seen: set[str] = set();
    has total: int = 0;

    can collect with Room entry {
        if here.name in self.seen {
            return;
        }
        self.seen.add(here.name);
        self.total += here.gold;
        targets = [here ->:Door:->];
        doors = [edge here ->:Door:->];
        i = 0;
        for d in doors {
            if (not d.locked) or (d.key in self.keys) {
                visit targets[i];
            }
            i += 1;
        }
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    w spawn start;
    return w.total;
}

def unlock(r: Room, key: str) -> int {
    count = 0;
    for d in [edge r ->:Door:->] {
        if d.locked and d.key == key {
            d.locked = False;
            count += 1;
        }
    }
    return count;
}

def brick_up(r: Room) -> int {
    out_doors = [edge r ->:Door:->];
    in_doors = [edge r <-:Door:<-];
    count = len(out_doors) + len(in_doors);
    for d in out_doors {
        if d in in_doors {
            count -= 1;
        }
    }
    for d in out_doors {
        del d;
    }
    for d in in_doors {
        del d;
    }
    return count;
}

with entry {
    hall = Room(name="Hall", gold=0);
    vault = Room(name="Vault", gold=50);
    cell = Room(name="Cell", gold=5);
    door(hall, vault, locked=True, key="brass");
    door(vault, hall);
    door(hall, cell);

    print("open exits from Hall:", open_exits(hall));
    print("entrances into Vault:", entrances(vault));
    print("loot without keys:", loot(hall, []));
    print("loot with brass key:", loot(hall, ["brass"]));

    unlocked = unlock(hall, "brass");
    print("doors unlocked:", unlocked);
    print("open exits from Hall now:", open_exits(hall));

    removed = brick_up(cell);
    print("doors removed at Cell:", removed);
}
